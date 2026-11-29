// Funções auxiliares do instalador (compiladas pelo PowerShell 5.1 com Add-Type: só C# 5).
// - Monitor: resolução e Hz atuais do monitor principal
// - Ícone: extrai o maior ícone de um .exe
// - Arte: gera ícone com selo de dois jogadores e logo com a pílula SPLIT-SCREEN
// - Steam: lê/grava shortcuts.vdf (VDF binário) e calcula o appid de atalhos fora da Steam
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;

namespace Bo1Kit
{
    public static class Monitor
    {
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        struct DEVMODE
        {
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
            public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
            public int dmFields, dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
            public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
            public short dmLogPixels;
            public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
            public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
        }

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        static extern bool EnumDisplaySettingsW(string device, int mode, ref DEVMODE dm);

        /// <summary>Devolve {largura, altura, hz} do modo atual do monitor indicado (ex.: \\.\DISPLAY1).</summary>
        public static int[] CurrentMode(string device)
        {
            DEVMODE dm = new DEVMODE();
            dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
            if (!EnumDisplaySettingsW(device, -1, ref dm)) return null;
            return new int[] { dm.dmPelsWidth, dm.dmPelsHeight, dm.dmDisplayFrequency };
        }
    }

    public static class IconExtractor
    {
        const uint LOAD_LIBRARY_AS_DATAFILE = 0x2, LOAD_LIBRARY_AS_IMAGE_RESOURCE = 0x20;
        static readonly IntPtr RT_ICON = (IntPtr)3, RT_GROUP_ICON = (IntPtr)14;

        delegate bool EnumResNameProc(IntPtr hModule, IntPtr type, IntPtr name, IntPtr param);
        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern IntPtr LoadLibraryExW(string path, IntPtr file, uint flags);
        [DllImport("kernel32.dll")] static extern bool FreeLibrary(IntPtr h);
        [DllImport("kernel32.dll")] static extern bool EnumResourceNamesW(IntPtr h, IntPtr type, EnumResNameProc cb, IntPtr param);
        [DllImport("kernel32.dll")] static extern IntPtr FindResourceW(IntPtr h, IntPtr name, IntPtr type);
        [DllImport("kernel32.dll")] static extern IntPtr LoadResource(IntPtr h, IntPtr res);
        [DllImport("kernel32.dll")] static extern IntPtr LockResource(IntPtr data);
        [DllImport("kernel32.dll")] static extern uint SizeofResource(IntPtr h, IntPtr res);

        static byte[] Read(IntPtr module, IntPtr name, IntPtr type)
        {
            IntPtr res = FindResourceW(module, name, type);
            if (res == IntPtr.Zero) return null;
            uint size = SizeofResource(module, res);
            IntPtr ptr = LockResource(LoadResource(module, res));
            byte[] data = new byte[size];
            Marshal.Copy(ptr, data, 0, (int)size);
            return data;
        }

        /// <summary>Extrai o maior ícone do primeiro grupo de ícones do .exe e o devolve como Bitmap.</summary>
        public static Bitmap Largest(string exePath)
        {
            IntPtr module = LoadLibraryExW(exePath, IntPtr.Zero, LOAD_LIBRARY_AS_DATAFILE | LOAD_LIBRARY_AS_IMAGE_RESOURCE);
            if (module == IntPtr.Zero) throw new IOException("Não abriu " + exePath);
            try
            {
                IntPtr group = IntPtr.Zero;
                EnumResourceNamesW(module, RT_GROUP_ICON, delegate(IntPtr h, IntPtr t, IntPtr n, IntPtr p) { group = n; return false; }, IntPtr.Zero);
                if (group == IntPtr.Zero) throw new IOException("O .exe não tem ícone");
                byte[] dir = Read(module, group, RT_GROUP_ICON);
                int count = BitConverter.ToUInt16(dir, 4), bestId = -1, bestSize = -1;
                for (int i = 0; i < count; i++)
                {
                    int o = 6 + i * 14;
                    int w = dir[o] == 0 ? 256 : dir[o];
                    int bits = BitConverter.ToUInt16(dir, o + 6);
                    int score = w * 100 + bits;
                    if (score > bestSize) { bestSize = score; bestId = BitConverter.ToUInt16(dir, o + 12); }
                }
                byte[] img = Read(module, (IntPtr)bestId, RT_ICON);
                if (img.Length > 8 && img[0] == 0x89 && img[1] == 0x50) // PNG
                    return new Bitmap(new MemoryStream(img));
                // DIB: monta um .ico de uma imagem e deixa o GDI+ decodificar
                MemoryStream ico = new MemoryStream();
                BinaryWriter bw = new BinaryWriter(ico);
                bw.Write((ushort)0); bw.Write((ushort)1); bw.Write((ushort)1);
                for (int i = 0; i < count; i++)
                {
                    int o = 6 + i * 14;
                    if (BitConverter.ToUInt16(dir, o + 12) != bestId) continue;
                    bw.Write(dir, o, 12); bw.Write((uint)22);
                    break;
                }
                bw.Write(img);
                ico.Position = 0;
                return new Icon(ico).ToBitmap();
            }
            finally { FreeLibrary(module); }
        }
    }

    public static class Art
    {
        static readonly Color Red = Color.FromArgb(196, 30, 36);

        static FontFamily Family()
        {
            string[] names = { "Bahnschrift SemiBold Condensed", "Bahnschrift Condensed", "Bahnschrift", "Impact", "Arial" };
            InstalledFontCollection fonts = new InstalledFontCollection();
            foreach (string n in names)
                foreach (FontFamily f in fonts.Families)
                    if (string.Equals(f.Name, n, StringComparison.OrdinalIgnoreCase)) return f;
            return FontFamily.GenericSansSerif;
        }

        static Graphics G(Bitmap b)
        {
            Graphics g = Graphics.FromImage(b);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            return g;
        }

        /// <summary>Duas silhuetas (cabeça + ombros) brancas dentro do retângulo.</summary>
        static void Players(Graphics g, RectangleF r)
        {
            using (SolidBrush white = new SolidBrush(Color.White))
            {
                float rad = r.Height * 0.2f;
                foreach (float fx in new float[] { 0.32f, 0.68f })
                {
                    float cx = r.X + r.Width * fx;
                    g.FillEllipse(white, cx - rad, r.Y + r.Height * 0.08f, rad * 2, rad * 2);
                    g.FillPie(white, cx - rad * 2f, r.Y + r.Height * 0.52f, rad * 4f, r.Height * 0.93f, 180, 180);
                }
            }
        }

        static GraphicsPath Pill(RectangleF r)
        {
            GraphicsPath p = new GraphicsPath();
            float d = r.Height;
            p.AddArc(r.X, r.Y, d, d, 90, 180);
            p.AddArc(r.Right - d, r.Y, d, d, 270, 180);
            p.CloseFigure();
            return p;
        }

        /// <summary>Ícone 256x256 do jogo com um selo redondo de dois jogadores no canto (sem texto).</summary>
        public static Bitmap Icon(Bitmap source)
        {
            Bitmap b = new Bitmap(256, 256, PixelFormat.Format32bppArgb);
            using (Graphics g = G(b))
            {
                g.DrawImage(source, 0, 0, 256, 256);
                float d = 118, x = 256 - d, y = 256 - d;
                using (SolidBrush dark = new SolidBrush(Color.FromArgb(14, 14, 18)))
                using (SolidBrush red = new SolidBrush(Red))
                {
                    g.FillEllipse(dark, x, y, d, d);
                    g.FillEllipse(red, x + 7, y + 7, d - 14, d - 14);
                }
                using (GraphicsPath clip = new GraphicsPath())
                {
                    clip.AddEllipse(x + 22, y + 22, d - 44, d - 44);
                    g.SetClip(clip);
                    Players(g, new RectangleF(x + (d - 81) / 2, y + (d - 54) / 2 + 4, 81, 54));
                    g.ResetClip();
                }
            }
            return b;
        }

        /// <summary>Logo original recortada com a pílula SPLIT-SCREEN pequena embaixo.</summary>
        public static Bitmap Logo(Bitmap source)
        {
            Rectangle box = OpaqueBounds(source);
            int pillW = (int)(box.Width * 0.42), pillH = (int)(pillW * 96f / 340f), gap = 18;
            Bitmap b = new Bitmap(box.Width, box.Height + gap + pillH + 8, PixelFormat.Format32bppArgb);
            using (Graphics g = G(b))
            {
                g.DrawImage(source, new Rectangle(0, 0, box.Width, box.Height), box, GraphicsUnit.Pixel);
                RectangleF pill = new RectangleF((box.Width - pillW) / 2f, box.Height + gap, pillW, pillH);
                using (GraphicsPath shadow = Pill(new RectangleF(pill.X + 3, pill.Y + 5, pill.Width, pill.Height)))
                using (SolidBrush sb = new SolidBrush(Color.FromArgb(110, 0, 0, 0))) g.FillPath(sb, shadow);
                using (GraphicsPath p = Pill(pill))
                using (SolidBrush red = new SolidBrush(Red)) g.FillPath(red, p);
                float icoH = pillH * 0.62f, icoW = icoH * 1.5f, pad = pillH * 0.32f;
                Players(g, new RectangleF(pill.X + pad, pill.Y + (pillH - icoH) / 2 + pillH * 0.04f, icoW, icoH));
                using (StringFormat sf = new StringFormat(StringFormatFlags.NoWrap))
                {
                    sf.Alignment = StringAlignment.Center; sf.LineAlignment = StringAlignment.Center;
                    RectangleF text = new RectangleF(pill.X + pad + icoW, pill.Y, pill.Width - pad * 1.6f - icoW, pillH);
                    // maior fonte que cabe numa linha só
                    float size = pillH * 0.6f;
                    Font f = new Font(Family(), size, FontStyle.Bold, GraphicsUnit.Pixel);
                    while (size > 6 && g.MeasureString("SPLIT-SCREEN", f, PointF.Empty, sf).Width > text.Width)
                    {
                        f.Dispose(); size -= 1; f = new Font(Family(), size, FontStyle.Bold, GraphicsUnit.Pixel);
                    }
                    g.DrawString("SPLIT-SCREEN", f, Brushes.White, text, sf);
                    f.Dispose();
                }
            }
            return b;
        }

        static Rectangle OpaqueBounds(Bitmap b)
        {
            int minX = b.Width, minY = b.Height, maxX = -1, maxY = -1;
            for (int y = 0; y < b.Height; y++)
                for (int x = 0; x < b.Width; x++)
                    if (b.GetPixel(x, y).A > 8)
                    {
                        if (x < minX) minX = x; if (x > maxX) maxX = x;
                        if (y < minY) minY = y; if (y > maxY) maxY = y;
                    }
            if (maxX < 0) return new Rectangle(0, 0, b.Width, b.Height);
            return Rectangle.FromLTRB(minX, minY, maxX + 1, maxY + 1);
        }

        /// <summary>Grava um .ico com várias resoluções (entradas PNG, aceitas desde o Windows Vista).</summary>
        public static void SaveIco(Bitmap img, string path)
        {
            int[] sizes = { 256, 64, 48, 32, 24, 16 };
            List<byte[]> pngs = new List<byte[]>();
            foreach (int s in sizes)
                using (Bitmap r = new Bitmap(s, s, PixelFormat.Format32bppArgb))
                {
                    using (Graphics g = G(r)) g.DrawImage(img, 0, 0, s, s);
                    MemoryStream ms = new MemoryStream(); r.Save(ms, ImageFormat.Png); pngs.Add(ms.ToArray());
                }
            using (BinaryWriter w = new BinaryWriter(File.Create(path)))
            {
                w.Write((ushort)0); w.Write((ushort)1); w.Write((ushort)sizes.Length);
                int offset = 6 + 16 * sizes.Length;
                for (int i = 0; i < sizes.Length; i++)
                {
                    w.Write((byte)(sizes[i] >= 256 ? 0 : sizes[i])); w.Write((byte)(sizes[i] >= 256 ? 0 : sizes[i]));
                    w.Write((byte)0); w.Write((byte)0); w.Write((ushort)1); w.Write((ushort)32);
                    w.Write((uint)pngs[i].Length); w.Write((uint)offset); offset += pngs[i].Length;
                }
                foreach (byte[] p in pngs) w.Write(p);
            }
        }
    }

    /// <summary>Um nó do VDF binário: mapa (filhos), texto ou inteiro de 32 bits.</summary>
    public class VdfNode
    {
        public string Key; public byte Type; public string Text; public uint Int;
        public List<VdfNode> Children = new List<VdfNode>();
        public VdfNode Get(string key)
        {
            foreach (VdfNode c in Children) if (string.Equals(c.Key, key, StringComparison.OrdinalIgnoreCase)) return c;
            return null;
        }
        public void SetText(string key, string value) { Set(key, 1).Text = value; }
        public void SetInt(string key, uint value) { Set(key, 2).Int = value; }
        VdfNode Set(string key, byte type)
        {
            VdfNode n = Get(key);
            if (n == null) { n = new VdfNode(); n.Key = key; Children.Add(n); }
            n.Type = type;
            return n;
        }
    }

    public static class Steam
    {
        static readonly uint[] Table = MakeTable();
        static uint[] MakeTable()
        {
            uint[] t = new uint[256];
            for (uint i = 0; i < 256; i++)
            {
                uint c = i;
                for (int k = 0; k < 8; k++) c = (c & 1) != 0 ? 0xEDB88320u ^ (c >> 1) : c >> 1;
                t[i] = c;
            }
            return t;
        }

        public static uint Crc32(string s)
        {
            uint c = 0xFFFFFFFFu;
            foreach (byte b in Encoding.UTF8.GetBytes(s)) c = Table[(c ^ b) & 0xFF] ^ (c >> 8);
            return c ^ 0xFFFFFFFFu;
        }

        /// <summary>appid que o Steam usa para um atalho fora da Steam (exe entre aspas + nome).</summary>
        public static uint ShortcutAppId(string quotedExe, string name) { return Crc32(quotedExe + name) | 0x80000000u; }

        /// <summary>Id longo usado em steam://rungameid/.</summary>
        public static string RunGameId(uint appid) { return (((ulong)appid << 32) | 0x02000000UL).ToString(); }

        public static VdfNode Load(string path)
        {
            if (!File.Exists(path)) { VdfNode empty = new VdfNode(); empty.Key = "shortcuts"; return empty; }
            byte[] buf = File.ReadAllBytes(path);
            int p = 0;
            if (buf[p++] != 0) throw new InvalidDataException("shortcuts.vdf com formato inesperado");
            VdfNode root = new VdfNode(); root.Key = Str(buf, ref p); root.Type = 0;
            ReadMap(buf, ref p, root);
            return root;
        }

        static string Str(byte[] b, ref int p)
        {
            int e = Array.IndexOf(b, (byte)0, p);
            string s = Encoding.UTF8.GetString(b, p, e - p); p = e + 1; return s;
        }

        static void ReadMap(byte[] b, ref int p, VdfNode parent)
        {
            for (;;)
            {
                byte t = b[p++];
                if (t == 8) return;
                VdfNode n = new VdfNode(); n.Type = t; n.Key = Str(b, ref p);
                if (t == 0) ReadMap(b, ref p, n);
                else if (t == 1) n.Text = Str(b, ref p);
                else if (t == 2) { n.Int = BitConverter.ToUInt32(b, p); p += 4; }
                else throw new InvalidDataException("tipo VDF desconhecido: " + t);
                parent.Children.Add(n);
            }
        }

        public static void Save(VdfNode root, string path)
        {
            MemoryStream ms = new MemoryStream();
            // 00 "shortcuts" <entradas> 08 (fecha o mapa) 08 (fim do arquivo)
            ms.WriteByte(0); WriteStr(ms, root.Key); WriteMap(ms, root); ms.WriteByte(8); ms.WriteByte(8);
            File.WriteAllBytes(path, ms.ToArray());
        }

        static void WriteStr(MemoryStream ms, string s) { byte[] b = Encoding.UTF8.GetBytes(s); ms.Write(b, 0, b.Length); ms.WriteByte(0); }

        static void WriteMap(MemoryStream ms, VdfNode m)
        {
            foreach (VdfNode n in m.Children)
            {
                ms.WriteByte(n.Type); WriteStr(ms, n.Key);
                if (n.Type == 0) { WriteMap(ms, n); ms.WriteByte(8); }
                else if (n.Type == 1) WriteStr(ms, n.Text ?? "");
                else { byte[] b = BitConverter.GetBytes(n.Int); ms.Write(b, 0, 4); }
            }
        }

        /// <summary>Cria ou atualiza o atalho com este nome. Devolve o appid.</summary>
        public static uint Upsert(VdfNode root, string name, string exe, string startDir, string icon, string launchOptions)
        {
            string quoted = "\"" + exe + "\"";
            VdfNode entry = null;
            foreach (VdfNode e in root.Children)
            {
                VdfNode n = e.Get("AppName") ?? e.Get("appname");
                if (n != null && n.Text == name) { entry = e; break; }
            }
            if (entry == null)
            {
                entry = new VdfNode(); entry.Type = 0; entry.Key = root.Children.Count.ToString();
                root.Children.Add(entry);
            }
            uint appid = ShortcutAppId(quoted, name);
            entry.SetInt("appid", appid);
            entry.SetText("AppName", name);
            entry.SetText("Exe", quoted);
            entry.SetText("StartDir", startDir);
            entry.SetText("icon", icon);
            entry.SetText("ShortcutPath", "");
            entry.SetText("LaunchOptions", launchOptions);
            entry.SetInt("IsHidden", 0);
            entry.SetInt("AllowDesktopConfig", 1);
            entry.SetInt("AllowOverlay", 1);
            entry.SetInt("OpenVR", 0);
            entry.SetInt("Devkit", 0);
            entry.SetText("DevkitGameID", "");
            entry.SetInt("DevkitOverrideAppID", 0);
            if (entry.Get("LastPlayTime") == null) entry.SetInt("LastPlayTime", 0);
            entry.SetText("FlatpakAppID", "");
            entry.SetText("sortas", "");
            if (entry.Get("tags") == null) { VdfNode tags = new VdfNode(); tags.Type = 0; tags.Key = "tags"; entry.Children.Add(tags); }
            return appid;
        }

        /// <summary>Remove os atalhos com estes nomes e renumera as chaves 0..n-1.</summary>
        public static int Remove(VdfNode root, string[] names)
        {
            int removed = root.Children.RemoveAll(delegate(VdfNode e)
            {
                VdfNode n = e.Get("AppName");
                return n != null && Array.IndexOf(names, n.Text) >= 0;
            });
            for (int i = 0; i < root.Children.Count; i++) root.Children[i].Key = i.ToString();
            return removed;
        }
    }
}
