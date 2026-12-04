<#
  Janelas do kit (iniciador): um componente só, tema escuro com o vermelho do selo de split-screen.

  Show-KitDialog -Heading 'Título' -Text 'Texto de apoio' -Buttons 'Principal', 'Secundário'
      [-InputText 'valor inicial' -Placeholder '26.12.34.56' -Validate { param($v) 'mensagem de erro' ou $null }]
      [-Big 'texto grande'] [-Hint 'dica'] [-Details 'texto pequeno'] [-Checkbox 'opção'] [-Link 'texto|url']
      [-Choices 'Opção|detalhe', ... -ChoiceIndex 0] [-Chips 'recente1', ... (lista do campo)] [-PasteButton]
  Devolve @{ Button = texto do botão; Index = posição do botão (0 = principal) ou $null se fechou; Input = '...'; Checked = $true/$false; Choice = índice }
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
if (-not ('Bo1KitUi.KitSelect' -as [type])) {
    Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
using System.Windows.Forms;

namespace Bo1KitUi {
    public static class Native {
        [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr hWnd, int msg, IntPtr wParam, string lParam);
        [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int value, int size);
        [DllImport("user32.dll")] public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint modifiers, uint vk);
        [DllImport("user32.dll")] public static extern bool UnregisterHotKey(IntPtr hWnd, int id);
        [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
        [DllImport("xinput1_4.dll", EntryPoint = "XInputGetState")] static extern int XInputGetState14(int user, byte[] state);
        [DllImport("xinput9_1_0.dll", EntryPoint = "XInputGetState")] static extern int XInputGetState910(int user, byte[] state);
        // Controles conectados (slots XInput 0..3), na mesma numeração que o jogo usa
        public static int[] ConnectedPads() {
            System.Collections.Generic.List<int> list = new System.Collections.Generic.List<int>();
            for (int i = 0; i < 4; i++) {
                byte[] state = new byte[16];
                int r;
                try { r = XInputGetState14(i, state); } catch (DllNotFoundException) { r = XInputGetState910(i, state); }
                if (r == 0) list.Add(i);
            }
            return list.ToArray();
        }
    }

    // Selo do jogador: círculo com o número na cor do jogador + nome ao lado.
    public class KitPlayerTag : Control {
        public string Number = "1"; public Color Badge = Theme.Accent;
        public KitPlayerTag() { SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true); }
        protected override void OnPaint(PaintEventArgs e) {
            Graphics g = e.Graphics; g.Clear(BackColor); g.SmoothingMode = SmoothingMode.AntiAlias;
            float d = 26, y = (Height - d) / 2f;
            using (SolidBrush b = new SolidBrush(Badge)) g.FillEllipse(b, 0, y, d, d);
            using (Font f = new Font(Font.FontFamily, Font.Size - 1, FontStyle.Bold))
                TextRenderer.DrawText(g, Number, f, new Rectangle(0, (int)y, (int)d, (int)d), Color.White, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPrefix);
            TextRenderer.DrawText(g, Text, Font, new Rectangle((int)d + 12, 0, Width - (int)d - 12, Height), Theme.Text, TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.NoPrefix);
        }
    }

    // Dispositivo fixo (sem moldura, para não parecer um campo desligado): ícone + texto.
    public class KitDeviceLabel : Control {
        public string Icon = "keyboard"; public Color TextColor = Theme.TextSoft;
        public KitDeviceLabel() { SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true); }
        protected override void OnTextChanged(EventArgs e) { Invalidate(); base.OnTextChanged(e); }
        protected override void OnPaint(PaintEventArgs e) {
            Graphics g = e.Graphics; g.Clear(BackColor);
            Theme.Icon(g, Icon, new PointF(14 + 10, Height / 2f), TextColor);
            TextRenderer.DrawText(g, Text, Font, new Rectangle(44, 0, Width - 44, Height), TextColor, TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix);
        }
    }

    // Abas do painel: texto, sublinhado vermelho na aba ativa.
    public class KitTabs : Control {
        string[] items = new string[0]; int selected, hover = -1;
        public event EventHandler SelectedIndexChanged;
        public KitTabs() {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
            Cursor = Cursors.Hand;
        }
        public string[] Items { get { return items; } set { items = value ?? new string[0]; Invalidate(); } }
        public int SelectedIndex {
            get { return selected; }
            set { if (value != selected) { selected = value; Invalidate(); if (SelectedIndexChanged != null) SelectedIndexChanged(this, EventArgs.Empty); } }
        }
        Rectangle Slot(Graphics g, int i) {
            int x = 0;
            for (int k = 0; k < i; k++) x += TextRenderer.MeasureText(g, items[k], Font).Width + 28;
            return new Rectangle(x, 0, TextRenderer.MeasureText(g, items[i], Font).Width + 4, Height);
        }
        int HitTest(Point p) {
            using (Graphics g = CreateGraphics()) for (int i = 0; i < items.Length; i++) if (Slot(g, i).Contains(p)) return i;
            return -1;
        }
        protected override void OnMouseMove(MouseEventArgs e) { int h = HitTest(e.Location); if (h != hover) { hover = h; Invalidate(); } base.OnMouseMove(e); }
        protected override void OnMouseLeave(EventArgs e) { hover = -1; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnMouseDown(MouseEventArgs e) { int h = HitTest(e.Location); if (h >= 0) SelectedIndex = h; base.OnMouseDown(e); }
        protected override void OnPaint(PaintEventArgs e) {
            Graphics g = e.Graphics;
            g.Clear(BackColor);
            using (Pen line = new Pen(Theme.Border)) g.DrawLine(line, 0, Height - 1, Width, Height - 1);
            for (int i = 0; i < items.Length; i++) {
                Rectangle r = Slot(g, i);
                Color c = i == selected ? Theme.Text : (i == hover ? Theme.TextSoft : Theme.Muted);
                TextRenderer.DrawText(g, items[i], Font, new Rectangle(r.X, 0, r.Width, Height - 4), c, TextFormatFlags.VerticalCenter | TextFormatFlags.HorizontalCenter | TextFormatFlags.NoPrefix);
                if (i == selected) using (SolidBrush b = new SolidBrush(Theme.Accent)) g.FillRectangle(b, r.X, Height - 3, r.Width, 3);
            }
        }
    }

    // Tecla de atalho global (ex.: F6 enquanto o jogo roda). Pressed dispara na thread da interface.
    public class HotkeyWindow : NativeWindow, IDisposable {
        public event EventHandler Pressed;
        public readonly bool Registered;
        public HotkeyWindow(uint modifiers, uint vk) {
            CreateHandle(new CreateParams());
            Registered = Native.RegisterHotKey(Handle, 1, modifiers | 0x4000, vk);   // 0x4000 = MOD_NOREPEAT
        }
        protected override void WndProc(ref Message m) {
            if (m.Msg == 0x0312 && Pressed != null) Pressed(this, EventArgs.Empty);   // WM_HOTKEY
            base.WndProc(ref m);
        }
        public void Dispose() { Native.UnregisterHotKey(Handle, 1); DestroyHandle(); }
    }

    // Cores do tema (as mesmas de $Script:KitUi) e desenhos pequenos: seta e check
    public static class Theme {
        public static Color Surface = Color.FromArgb(30, 33, 40);
        public static Color SurfaceHi = Color.FromArgb(37, 41, 49);
        public static Color Popup = Color.FromArgb(27, 30, 36);
        public static Color Row = Color.FromArgb(44, 49, 59);
        public static Color Border = Color.FromArgb(52, 57, 67);
        public static Color BorderHi = Color.FromArgb(82, 88, 100);
        public static Color Focus = Color.FromArgb(118, 125, 138);
        public static Color Text = Color.FromArgb(236, 237, 238);
        public static Color TextSoft = Color.FromArgb(206, 209, 213);
        public static Color Muted = Color.FromArgb(140, 146, 152);
        public static Color Accent = Color.FromArgb(196, 30, 36);
        public static Color AccentHi = Color.FromArgb(232, 64, 70);

        public static GraphicsPath Round(RectangleF r, float radius) {
            GraphicsPath p = new GraphicsPath();
            float d = radius * 2;
            p.AddArc(r.X, r.Y, d, d, 180, 90);
            p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
            p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            p.CloseFigure();
            return p;
        }
        public static void Chevron(Graphics g, PointF c, float size, bool up, Color color) {
            float h = size / 2f, v = size / 4f, s = up ? -1 : 1;
            using (Pen pen = new Pen(color, 1.7f)) {
                pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round; pen.LineJoin = LineJoin.Round;
                g.DrawLines(pen, new PointF[] { new PointF(c.X - h, c.Y - s * v), new PointF(c.X, c.Y + s * v), new PointF(c.X + h, c.Y - s * v) });
            }
        }
        public static void Check(Graphics g, PointF c, float size, Color color) {
            using (Pen pen = new Pen(color, 2f)) {
                pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round; pen.LineJoin = LineJoin.Round;
                g.DrawLines(pen, new PointF[] { new PointF(c.X - size * 0.5f, c.Y), new PointF(c.X - size * 0.15f, c.Y + size * 0.35f), new PointF(c.X + size * 0.5f, c.Y - size * 0.35f) });
            }
        }
        // Ícones do kit: traço de 1.5 px, caixa de 18 px, centrados em c
        public static void Icon(Graphics g, string name, PointF c, Color color) {
            SmoothingMode old = g.SmoothingMode; g.SmoothingMode = SmoothingMode.AntiAlias;
            using (Pen pen = new Pen(color, 1.5f)) using (SolidBrush b = new SolidBrush(color)) {
                pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round; pen.LineJoin = LineJoin.Round;
                float x = c.X, y = c.Y;
                if (name == "keyboard") {
                    using (GraphicsPath gp = Round(new RectangleF(x - 9, y - 6, 18, 12), 2.5f)) g.DrawPath(pen, gp);
                    for (int r = 0; r < 2; r++) for (int k = 0; k < 4; k++) g.FillRectangle(b, x - 6.2f + k * 3.6f, y - 3.4f + r * 2.9f, 1.6f, 1.6f);
                    g.DrawLine(pen, x - 3.5f, y + 3f, x + 3.5f, y + 3f);
                } else if (name == "gamepad") {
                    using (GraphicsPath gp = new GraphicsPath()) {
                        gp.AddArc(x - 9.5f, y - 5.5f, 8, 8, 180, 90);
                        gp.AddLine(x - 5.5f, y - 5.5f, x + 5.5f, y - 5.5f);
                        gp.AddArc(x + 1.5f, y - 5.5f, 8, 8, 270, 90);
                        gp.AddBezier(x + 9.5f, y - 1.5f, x + 10.5f, y + 4f, x + 9.5f, y + 7f, x + 7f, y + 6.5f);
                        gp.AddBezier(x + 7f, y + 6.5f, x + 5f, y + 6f, x + 4f, y + 3f, x + 2.5f, y + 3f);
                        gp.AddLine(x + 2.5f, y + 3f, x - 2.5f, y + 3f);
                        gp.AddBezier(x - 2.5f, y + 3f, x - 4f, y + 3f, x - 5f, y + 6f, x - 7f, y + 6.5f);
                        gp.AddBezier(x - 7f, y + 6.5f, x - 9.5f, y + 7f, x - 10.5f, y + 4f, x - 9.5f, y - 1.5f);
                        gp.CloseFigure();
                        g.DrawPath(pen, gp);
                    }
                    g.DrawLine(pen, x - 5.5f, y - 2.2f, x - 5.5f, y + 1.2f);
                    g.DrawLine(pen, x - 7.2f, y - 0.5f, x - 3.8f, y - 0.5f);
                    g.FillEllipse(b, x + 4.2f, y - 2.6f, 2f, 2f);
                    g.FillEllipse(b, x + 2.2f, y - 0.4f, 2f, 2f);
                } else if (name == "copy") {
                    using (GraphicsPath gp = Round(new RectangleF(x - 3.5f, y - 4.5f, 9, 11), 2)) g.DrawPath(pen, gp);
                    g.DrawLines(pen, new PointF[] { new PointF(x - 6f, y + 2.5f), new PointF(x - 6f, y - 6.5f), new PointF(x + 2f, y - 6.5f) });
                } else if (name == "check") {
                    Check(g, c, 10, color);
                }
            }
            g.SmoothingMode = old;
        }
        public static string[] Split(string item) {
            string[] p = (item ?? "").Split(new char[] { '|' }, 2);
            return new string[] { p[0], p.Length > 1 ? p[1] : "" };
        }
    }

    // Lista que abre embaixo do campo. Cada item pode ser "texto|detalhe" (o detalhe aparece apagado à direita).
    public class KitList : Control {
        readonly string[] items; readonly int visible; readonly Font detailFont;
        int hover, top; readonly bool twoLine;
        public int Selected, Picked = -1, ItemHeight;
        public event EventHandler ItemPicked, Cancelled;

        public KitList(string[] items, int selected, Font font, int width, int maxVisible) : this(items, selected, font, width, maxVisible, false) { }
        public KitList(string[] items, int selected, Font font, int width, int maxVisible, bool twoLine) {
            this.twoLine = twoLine;
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.Selectable, true);
            this.items = items; Selected = selected; hover = selected; Font = font;
            detailFont = new Font(font.FontFamily, font.Size * 0.78f, FontStyle.Regular, font.Unit);
            ItemHeight = twoLine ? font.Height + detailFont.Height + 16 : font.Height + 18;
            visible = Math.Min(items.Length, Math.Max(1, maxVisible));
            Size = new Size(width, visible * ItemHeight + 10);
            EnsureVisible(Math.Max(0, selected));
            Cursor = Cursors.Hand;
        }
        int IndexAt(Point p) {
            if (p.Y < 5 || p.Y >= Height - 5) return -1;
            int i = (p.Y - 5) / ItemHeight + top;
            return i < items.Length ? i : -1;
        }
        void EnsureVisible(int i) {
            if (i < top) top = i; else if (i >= top + visible) top = i - visible + 1;
        }
        void Pick(int i) {
            if (i < 0 || i >= items.Length) return;
            Picked = i; Selected = i;
            if (ItemPicked != null) ItemPicked(this, EventArgs.Empty);
        }
        protected override void OnMouseMove(MouseEventArgs e) { int i = IndexAt(e.Location); if (i != hover) { hover = i; Invalidate(); } base.OnMouseMove(e); }
        protected override void OnMouseUp(MouseEventArgs e) { if (e.Button == MouseButtons.Left) Pick(IndexAt(e.Location)); base.OnMouseUp(e); }
        protected override void OnMouseWheel(MouseEventArgs e) {
            int t = Math.Max(0, Math.Min(items.Length - visible, top + (e.Delta > 0 ? -1 : 1)));
            if (t != top) { top = t; hover = IndexAt(PointToClient(Cursor.Position)); Invalidate(); }
        }
        protected override bool IsInputKey(Keys k) {
            return k == Keys.Up || k == Keys.Down || k == Keys.Enter || k == Keys.Escape || k == Keys.Home || k == Keys.End || k == Keys.Space || base.IsInputKey(k);
        }
        protected override void OnKeyDown(KeyEventArgs e) {
            int h = hover < 0 ? Math.Max(0, Selected) : hover;
            switch (e.KeyCode) {
                case Keys.Down: h = Math.Min(items.Length - 1, h + 1); break;
                case Keys.Up: h = Math.Max(0, h - 1); break;
                case Keys.Home: h = 0; break;
                case Keys.End: h = items.Length - 1; break;
                case Keys.Enter: case Keys.Space: Pick(h); e.Handled = true; return;
                case Keys.Escape: if (Cancelled != null) Cancelled(this, EventArgs.Empty); e.Handled = true; return;
                default: base.OnKeyDown(e); return;
            }
            hover = h; EnsureVisible(h); Invalidate(); e.Handled = true;
        }
        protected override void OnPaint(PaintEventArgs e) {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.Clear(Theme.Popup);
            using (Pen p = new Pen(Theme.Border)) g.DrawRectangle(p, 0, 0, Width - 1, Height - 1);
            for (int i = top; i < Math.Min(items.Length, top + visible); i++) {
                Rectangle r = new Rectangle(5, 5 + (i - top) * ItemHeight, Width - 10, ItemHeight);
                if (i == hover) using (SolidBrush b = new SolidBrush(Theme.Row)) using (GraphicsPath gp = Theme.Round(r, 4)) g.FillPath(b, gp);
                string[] t = Theme.Split(items[i]);
                bool sel = i == Selected;
                Rectangle tr = new Rectangle(r.X + 12, r.Y, r.Width - 12 - 34, r.Height);
                Color main = sel || i == hover ? Theme.Text : Theme.TextSoft;
                TextFormatFlags left = TextFormatFlags.Left | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
                if (twoLine && t[1].Length > 0) {
                    int y = r.Y + (r.Height - Font.Height - detailFont.Height - 2) / 2;
                    TextRenderer.DrawText(g, t[0], Font, new Rectangle(tr.X, y, tr.Width, Font.Height), main, left);
                    TextRenderer.DrawText(g, t[1], detailFont, new Rectangle(tr.X, y + Font.Height + 2, tr.Width, detailFont.Height), Theme.Muted, left);
                } else {
                    TextRenderer.DrawText(g, t[0], Font, tr, main, left | TextFormatFlags.VerticalCenter);
                    if (t[1].Length > 0)
                        TextRenderer.DrawText(g, t[1], detailFont, tr, Theme.Muted, TextFormatFlags.VerticalCenter | TextFormatFlags.Right | TextFormatFlags.NoPrefix);
                }
                if (sel) Theme.Check(g, new PointF(r.Right - 18, r.Y + r.Height / 2f), 11, Theme.AccentHi);
            }
            if (items.Length > visible) {
                float track = Height - 14, thumb = Math.Max(24, track * visible / items.Length);
                float y = 7 + (track - thumb) * top / (items.Length - visible);
                using (SolidBrush b = new SolidBrush(Theme.BorderHi)) using (GraphicsPath gp = Theme.Round(new RectangleF(Width - 5, y, 3, thumb), 1.5f)) g.FillPath(b, gp);
            }
        }
        protected override void Dispose(bool disposing) { if (disposing) detailFont.Dispose(); base.Dispose(disposing); }
    }

    // Abre/fecha a lista embaixo de um controle (o clique que fecha a lista não a reabre)
    public class KitPopup {
        sealed class Flat : ToolStripProfessionalRenderer {
            protected override void OnRenderToolStripBorder(ToolStripRenderEventArgs e) { }
        }
        ToolStripDropDown drop; int closedAt = -10000;
        public int MaxVisible = 6, Gap = 4;
        public bool TwoLine;
        public event EventHandler OpenChanged;
        public bool IsOpen { get { return drop != null && !drop.IsDisposed && drop.Visible; } }

        public void Toggle(Control anchor, string[] items, int selected, Font font, Control focusBack, Action<int> picked) {
            if (IsOpen) { drop.Close(); return; }
            if (Environment.TickCount - closedAt < 250 || items == null || items.Length == 0) return;
            KitList list = new KitList(items, selected, font, anchor.Width, MaxVisible, TwoLine);
            ToolStripControlHost host = new ToolStripControlHost(list);
            host.Margin = Padding.Empty; host.Padding = Padding.Empty; host.AutoSize = false; host.Size = list.Size;
            ToolStripDropDown d = new ToolStripDropDown();
            d.Padding = Padding.Empty; d.Margin = Padding.Empty; d.AutoSize = false; d.Renderer = new Flat();
            d.BackColor = Theme.Popup; d.DropShadowEnabled = true;
            d.Items.Add(host); d.Size = list.Size;
            list.ItemPicked += delegate { d.Close(ToolStripDropDownCloseReason.ItemClicked); picked(list.Picked); };
            list.Cancelled += delegate { d.Close(); };
            d.Opened += delegate {
                int round = 3;  // Windows 11: cantos levemente arredondados
                Native.DwmSetWindowAttribute(d.Handle, 33, ref round, 4);
                list.Focus();
            };
            d.Closed += delegate {
                closedAt = Environment.TickCount;
                if (focusBack != null && !focusBack.IsDisposed) focusBack.Focus();
                if (OpenChanged != null) OpenChanged(this, EventArgs.Empty);
                d.BeginInvoke(new MethodInvoker(d.Dispose));
            };
            drop = d;
            d.Show(anchor, new Point(0, anchor.Height + Gap));
            if (OpenChanged != null) OpenChanged(this, EventArgs.Empty);
        }
    }

    // Select no tema do kit: texto à esquerda, seta à direita. Setas do teclado trocam a opção,
    // Espaço/F4/Alt+Seta abrem a lista; Enter continua indo para o botão principal.
    public class KitSelect : Control {
        string[] items = new string[0]; int selected = -1; bool hover;
        public string Icon;   // "gamepad", "keyboard"... desenhado antes do texto
        readonly KitPopup popup = new KitPopup();
        public event EventHandler SelectedIndexChanged;

        public KitSelect() {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.Selectable, true);
            TabStop = true; Cursor = Cursors.Hand;
            popup.OpenChanged += delegate { Invalidate(); };
        }
        public string[] Items { get { return items; } set { items = value ?? new string[0]; Invalidate(); } }
        public int MaxVisible { get { return popup.MaxVisible; } set { popup.MaxVisible = value; } }
        public int SelectedIndex {
            get { return selected; }
            set { if (value != selected) { selected = value; Invalidate(); if (SelectedIndexChanged != null) SelectedIndexChanged(this, EventArgs.Empty); } }
        }
        public bool IsOpen { get { return popup.IsOpen; } }
        public void Open() { if (!popup.IsOpen) Toggle(); }
        void Toggle() { popup.Toggle(this, items, selected, Font, this, delegate(int i) { SelectedIndex = i; }); }

        protected override void OnGotFocus(EventArgs e) { Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { Invalidate(); base.OnLostFocus(e); }
        protected override void OnMouseEnter(EventArgs e) { hover = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hover = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnMouseDown(MouseEventArgs e) {
            if (e.Button == MouseButtons.Left) { Focus(); Toggle(); }
            base.OnMouseDown(e);
        }
        protected override bool IsInputKey(Keys k) { return k == Keys.Up || k == Keys.Down || base.IsInputKey(k); }
        protected override void OnKeyDown(KeyEventArgs e) {
            if (e.KeyCode == Keys.Space || e.KeyCode == Keys.F4 || (e.Alt && e.KeyCode == Keys.Down)) { Toggle(); e.Handled = true; }
            else if (e.KeyCode == Keys.Down && items.Length > 0) { SelectedIndex = Math.Min(items.Length - 1, selected + 1); e.Handled = true; }
            else if (e.KeyCode == Keys.Up && items.Length > 0) { SelectedIndex = Math.Max(0, selected - 1); e.Handled = true; }
            base.OnKeyDown(e);
        }
        protected override void OnPaint(PaintEventArgs e) {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            bool open = popup.IsOpen;
            g.Clear(hover || open ? Theme.SurfaceHi : Theme.Surface);
            Color border = Focused || open ? Theme.Focus : (hover ? Theme.BorderHi : Theme.Border);
            using (Pen p = new Pen(border)) g.DrawRectangle(p, 0, 0, Width - 1, Height - 1);
            int tx = 14;
            if (!string.IsNullOrEmpty(Icon)) { Theme.Icon(g, Icon, new PointF(14 + 10, Height / 2f), Theme.TextSoft); tx = 44; }
            Rectangle tr = new Rectangle(tx, 0, Width - tx - 44, Height);
            if (selected >= 0 && selected < items.Length) {
                string[] t = Theme.Split(items[selected]);
                TextRenderer.DrawText(g, t[0], Font, tr, Theme.Text, TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix);
            }
            Theme.Chevron(g, new PointF(Width - 24, Height / 2f), 11, open, hover || open || Focused ? Theme.Text : Theme.Muted);
        }
    }

    // Botão discreto dentro do campo, ex.: "Colar" com ícone de prancheta. Largura automática pelo texto.
    public class KitFieldButton : Control {
        bool hover, down; string icon = "clipboard";
        public string Icon { get { return icon; } set { icon = value; Width = PreferredWidth; Invalidate(); } }
        public KitFieldButton() {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
            SetStyle(ControlStyles.Selectable, false);
            TabStop = false; Cursor = Cursors.Hand;
        }
        public int PreferredWidth { get { return string.IsNullOrEmpty(Text) ? 36 : TextRenderer.MeasureText(Text, Font).Width + 46; } }
        protected override void OnTextChanged(EventArgs e) { Width = PreferredWidth; base.OnTextChanged(e); }
        protected override void OnFontChanged(EventArgs e) { Width = PreferredWidth; base.OnFontChanged(e); }
        protected override void OnMouseEnter(EventArgs e) { hover = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hover = false; down = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnMouseDown(MouseEventArgs e) { down = true; Invalidate(); base.OnMouseDown(e); }
        protected override void OnMouseUp(MouseEventArgs e) { down = false; Invalidate(); base.OnMouseUp(e); }
        protected override void OnPaint(PaintEventArgs e) {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.Clear(BackColor);
            RectangleF pill = new RectangleF(4, 6, Width - 9, Height - 12);
            if (hover) using (SolidBrush b = new SolidBrush(down ? Theme.BorderHi : Theme.Row)) using (GraphicsPath gp = Theme.Round(pill, 4)) g.FillPath(b, gp);
            Color c = hover ? Theme.Text : Theme.Muted;
            float x = 14, cy = Height / 2f;
            if (icon == "x") {
                float cx = (Width - 1) / 2f, h = 4.5f;
                using (Pen pen = new Pen(c, 1.7f)) {
                    pen.StartCap = LineCap.Round; pen.EndCap = LineCap.Round;
                    g.DrawLine(pen, cx - h, cy - h, cx + h, cy + h);
                    g.DrawLine(pen, cx - h, cy + h, cx + h, cy - h);
                }
                return;
            }
            if (icon == "copy" || icon == "check") {
                Theme.Icon(g, icon, new PointF(x + 6, cy), icon == "check" ? Theme.Text : c);
                TextRenderer.DrawText(g, Text, Font, new Rectangle(32, 0, Width - 32, Height), icon == "check" ? Theme.Text : c,
                    TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.NoPrefix);
                return;
            }
            // prancheta: corpo arredondado + presilha no topo
            using (Pen pen = new Pen(c, 1.5f)) {
                using (GraphicsPath gp = Theme.Round(new RectangleF(x, cy - 6, 11, 13), 2)) g.DrawPath(pen, gp);
                g.FillRectangle(new SolidBrush(hover ? Theme.Row : BackColor), x + 3, cy - 8, 5, 4);
                using (GraphicsPath gp = Theme.Round(new RectangleF(x + 3, cy - 8, 5, 3.5f), 1)) g.DrawPath(pen, gp);
            }
            TextRenderer.DrawText(g, Text, Font, new Rectangle(32, 0, Width - 32, Height), c,
                TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.NoPrefix);
        }
    }

    // Botão de seta dentro de um campo de texto: abre a lista (ex.: IPs recentes) embaixo do campo inteiro
    public class KitDropButton : Control {
        bool hover; readonly KitPopup popup = new KitPopup();
        public string[] Items = new string[0];
        public Control DropAnchor, FocusBack;
        public int PickedIndex = -1, SelectedIndex = -1;
        public event EventHandler ItemPicked;

        public KitDropButton() {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
            SetStyle(ControlStyles.Selectable, false);
            TabStop = false; Cursor = Cursors.Hand;
            popup.OpenChanged += delegate { Invalidate(); };
        }
        public int MaxVisible { get { return popup.MaxVisible; } set { popup.MaxVisible = value; } }
        public bool TwoLine { get { return popup.TwoLine; } set { popup.TwoLine = value; } }
        public bool Divider = true;
        public string PickedText { get { return PickedIndex >= 0 ? Theme.Split(Items[PickedIndex])[0] : ""; } }
        public void Toggle() {
            Control anchor = DropAnchor ?? this;
            if (FocusBack != null) {
                SelectedIndex = -1;
                for (int i = 0; i < Items.Length; i++) if (Theme.Split(Items[i])[0] == FocusBack.Text.Trim()) { SelectedIndex = i; break; }
            }
            popup.Toggle(anchor, Items, SelectedIndex, Font, FocusBack, delegate(int i) {
                PickedIndex = i; if (ItemPicked != null) ItemPicked(this, EventArgs.Empty);
            });
        }
        protected override void OnMouseEnter(EventArgs e) { hover = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hover = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnMouseDown(MouseEventArgs e) { if (e.Button == MouseButtons.Left) Toggle(); base.OnMouseDown(e); }
        protected override void OnPaint(PaintEventArgs e) {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            bool open = popup.IsOpen;
            g.Clear(BackColor);
            if (Divider) using (Pen p = new Pen(Theme.Border)) g.DrawLine(p, 0, 10, 0, Height - 11);
            if (hover || open) using (SolidBrush b = new SolidBrush(Theme.Row)) using (GraphicsPath gp = Theme.Round(new RectangleF(5, 6, Width - 11, Height - 12), 4)) g.FillPath(b, gp);
            Theme.Chevron(g, new PointF((Width + 1) / 2f, Height / 2f), 11, open, hover || open ? Theme.Text : Theme.Muted);
        }
    }
}
'@
}
[void][Bo1KitUi.Native]::SetProcessDPIAware()
[System.Windows.Forms.Application]::EnableVisualStyles()

$Script:KitUi = @{
    Bg       = [System.Drawing.Color]::FromArgb(18, 20, 24)
    Surface  = [System.Drawing.Color]::FromArgb(30, 33, 40)
    Border   = [System.Drawing.Color]::FromArgb(52, 57, 67)
    Text     = [System.Drawing.Color]::FromArgb(236, 237, 238)
    Muted    = [System.Drawing.Color]::FromArgb(155, 161, 166)
    TextSoft = [System.Drawing.Color]::FromArgb(206, 209, 213)
    Accent   = [System.Drawing.Color]::FromArgb(196, 30, 36)
    AccentHi = [System.Drawing.Color]::FromArgb(222, 46, 52)
    Focus    = [System.Drawing.Color]::FromArgb(118, 125, 138)   # borda do campo em foco (neutra: vermelho parece erro)
    Error    = [System.Drawing.Color]::FromArgb(255, 120, 120)
    Width    = 440
    Control  = 44    # altura única de campos, listas e botões
}

function New-KitFont([float] $size, [string] $style = 'Regular', [string] $family = 'Segoe UI') {
    return New-Object System.Drawing.Font($family, $size, [System.Drawing.FontStyle]$style, [System.Drawing.GraphicsUnit]::Point)
}

function New-KitLabel([string] $text, $font, $color, [int] $top = 0, [int] $bottom = 0) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Font = $font; $l.ForeColor = $color; $l.AutoSize = $true
    $l.MaximumSize = New-Object System.Drawing.Size($Script:KitUi.Width, 0)
    $l.Margin = New-Object System.Windows.Forms.Padding(0, $top, 0, $bottom)
    return $l
}

function New-KitButton([string] $text, [bool] $primary) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.AutoSize = $true; $b.Height = $Script:KitUi.Control; $b.MinimumSize = New-Object System.Drawing.Size(110, $Script:KitUi.Control)
    $b.Padding = New-Object System.Windows.Forms.Padding(14, 0, 14, 0)
    $b.Margin = New-Object System.Windows.Forms.Padding(10, 0, 0, 0)
    $b.FlatStyle = 'Flat'; $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    $b.Font = New-KitFont 10 $(if ($primary) { 'Bold' } else { 'Regular' })
    if ($primary) {
        $b.BackColor = $Script:KitUi.Accent; $b.ForeColor = [System.Drawing.Color]::White
        $b.FlatAppearance.BorderSize = 0; $b.FlatAppearance.MouseOverBackColor = $Script:KitUi.AccentHi
        $b.FlatAppearance.MouseDownBackColor = $Script:KitUi.Accent
    } else {
        $b.BackColor = $Script:KitUi.Surface; $b.ForeColor = $Script:KitUi.Text
        $b.FlatAppearance.BorderColor = $Script:KitUi.Border; $b.FlatAppearance.BorderSize = 1
        $b.FlatAppearance.MouseOverBackColor = $Script:KitUi.Border
    }
    return $b
}

function New-KitInputField {
    # Campo de texto do kit: moldura com borda que acende no foco. Com -Chips vira uma lista suspensa (recentes)
    # editável; com -PasteButton ganha um botão "Colar" dentro do campo; com -ChipRemove, um X que remove o item salvo.
    # Devolve @{ Controls = controles para empilhar; Box = TextBox }
    param(
        [string] $InputText = '',
        [string] $Placeholder,
        [float] $InputSize = 14,
        [string] $InputLabel,
        [string[]] $Chips,
        [string[]] $ChipsDetail,
        [scriptblock] $ChipRemove,
        [string] $ChipRemoveTip,
        [switch] $PasteButton,
        [string] $PasteLabel = 'Paste',
        [scriptblock] $PasteFilter,
        [int] $Width = $Script:KitUi.Width
    )
    $ui = $Script:KitUi
    $controls = @()
# Campo: moldura com borda que acende no foco. Com -Chips vira uma lista suspensa (recentes) editável; com
# -PasteButton ganha um botão "Colar" ao lado, da mesma altura e no estilo dos outros botões.
    if ($InputLabel) { $controls += (New-KitLabel $InputLabel (New-KitFont 9.5 'Bold') $ui.Muted 14 0) }
    $rowHeight = $Script:KitUi.Control
    $row = New-Object System.Windows.Forms.Panel
    $row.Size = New-Object System.Drawing.Size($Width, $rowHeight)
    $row.Margin = New-Object System.Windows.Forms.Padding(0, $(if ($InputLabel) { 6 } else { 14 }), 0, 0)
    $frame = New-Object System.Windows.Forms.Panel
    $frame.BackColor = $ui.Border; $frame.Padding = New-Object System.Windows.Forms.Padding(1); $frame.Dock = 'Fill'
    $inner = New-Object System.Windows.Forms.Panel
    $inner.Dock = 'Fill'; $inner.BackColor = $ui.Surface; $inner.Padding = New-Object System.Windows.Forms.Padding(14, 0, 0, 0)
    $inner.Cursor = [System.Windows.Forms.Cursors]::IBeam
    $box = New-Object System.Windows.Forms.TextBox
    $box.BorderStyle = 'None'; $box.Dock = 'Fill'; $box.BackColor = $ui.Surface; $box.ForeColor = $ui.Text
    $box.Font = New-KitFont $InputSize; $box.Text = $InputText
    $boxWrap = New-Object System.Windows.Forms.Panel
    $boxWrap.Dock = 'Fill'; $boxWrap.BackColor = $ui.Surface; $boxWrap.Cursor = [System.Windows.Forms.Cursors]::IBeam
    $boxWrap.Padding = New-Object System.Windows.Forms.Padding(0, [int](($rowHeight - 2 - $box.PreferredHeight) / 2), 10, 0)
    $boxWrap.Controls.Add($box); $inner.Controls.Add($boxWrap)
    # clicar em qualquer parte vazia do campo põe o cursor no texto
    $focusBox = { $box.Focus() | Out-Null; $box.SelectionStart = $box.Text.Length }.GetNewClosure()
    $inner.Add_MouseDown($focusBox); $boxWrap.Add_MouseDown($focusBox)
    # Dock: o último adicionado encosta primeiro na direita -> ordem visual: [texto][Colar]|[seta]
    if ($Chips) {
        $drop = New-Object Bo1KitUi.KitDropButton
        $drop.Dock = 'Right'; $drop.Width = 44; $drop.BackColor = $ui.Surface; $drop.Font = New-KitFont 11
        $items = for ($i = 0; $i -lt $Chips.Count; $i++) { if ($ChipsDetail -and $ChipsDetail[$i]) { "$($Chips[$i])|$($ChipsDetail[$i])" } else { $Chips[$i] } }
        $drop.Items = [string[]]@($items); $drop.TwoLine = [bool]$ChipsDetail; $drop.DropAnchor = $frame; $drop.FocusBack = $box
        $drop.Add_ItemPicked({ $box.Text = $drop.PickedText; $box.SelectionStart = $box.Text.Length }.GetNewClosure())
        $box.Add_KeyDown({
            param($s, $e)
            if (($e.Alt -and $e.KeyCode -eq 'Down') -or $e.KeyCode -eq 'F4') { $drop.Toggle(); $e.Handled = $true }
        }.GetNewClosure())
    }
    if ($Chips -and $ChipRemove) {
        # X: remove dos salvos o IP que está no campo. Só aparece quando o texto é um item salvo.
        $remove = New-Object Bo1KitUi.KitFieldButton
        $remove.Dock = 'Right'; $remove.BackColor = $ui.Surface; $remove.Font = New-KitFont 10; $remove.Icon = 'x'
        if ($ChipRemoveTip) { (New-Object System.Windows.Forms.ToolTip).SetToolTip($remove, $ChipRemoveTip) }
        $syncRemove = { $remove.Visible = @($drop.Items | ForEach-Object { ($_ -split '\|', 2)[0] }) -contains $box.Text.Trim() }.GetNewClosure()
        $box.Add_TextChanged($syncRemove); & $syncRemove
        $remove.Add_Click({
            $value = $box.Text.Trim()
            if (& $ChipRemove $value) {
                $drop.Items = [string[]]@($drop.Items | Where-Object { ($_ -split '\|', 2)[0] -ne $value })
                $box.Text = ''
                if (-not $drop.Items.Count) { $drop.Visible = $false }
            }
            $box.Focus() | Out-Null; $box.SelectionStart = $box.Text.Length
        }.GetNewClosure())
        $inner.Controls.Add($remove)
    }
    if ($PasteButton) {
        $paste = New-Object Bo1KitUi.KitFieldButton
        $paste.Dock = 'Right'; $paste.BackColor = $ui.Surface; $paste.Font = New-KitFont 10; $paste.Text = $PasteLabel
        $paste.Add_Click({
            $clip = [System.Windows.Forms.Clipboard]::GetText()
            if ($PasteFilter) { $clip = & $PasteFilter $clip }
            if ($clip) { $box.Text = "$clip".Trim() }
            $box.Focus() | Out-Null; $box.SelectionStart = $box.Text.Length
        }.GetNewClosure())
        $inner.Controls.Add($paste)
    }
    if ($Chips) { $inner.Controls.Add($drop) }
    $frame.Controls.Add($inner); $row.Controls.Add($frame)
    $controls += $row
    $box.Add_GotFocus({ $frame.BackColor = $ui.Focus }.GetNewClosure())
    $box.Add_LostFocus({ $frame.BackColor = $ui.Border }.GetNewClosure())
    if ($Placeholder) {
        # Texto de exemplo (EM_SETCUEBANNER)
        $box.Add_HandleCreated({ param($s, $e) [void][Bo1KitUi.Native]::SendMessage($s.Handle, 0x1501, [IntPtr]1, $Placeholder) }.GetNewClosure())
    }
    return @{ Controls = $controls; Box = $box }
}

function Show-KitDialog {
    param(
        [string] $Title = 'Black Ops Split-Screen Kit',
        [Parameter(Mandatory)] [string] $Heading,
        [string] $Text,
        [string[]] $Buttons = @('OK'),
        [string] $Big,
        [string] $InputText,
        [string] $Placeholder,
        [float] $InputSize = 14,
        [scriptblock] $Validate,
        [string] $Hint,
        [string] $Details,
        [string] $Checkbox,
        [string] $Link,
        [string] $IconPath,
        [switch] $PasteButton,      # botão "Colar" dentro do campo
        [string] $InputLabel,       # rótulo pequeno acima do campo (deixa claro que dá para digitar)
        [string[]] $ChipsDetail,    # segunda linha de cada item da lista (ex.: último uso)
        [scriptblock] $ChipRemove,  # botão X no campo: recebe o item; devolve $true se removeu (a confirmação fica com quem chama)
        [string] $ChipRemoveTip,
        [scriptblock] $PasteFilter, # transforma o texto colado (ex.: extrai o IP de uma frase)
        [string[]] $Chips,          # itens da lista suspensa do campo (ex.: IPs recentes)
        [string] $PasteLabel = 'Paste',
        [string] $Busy,              # texto mostrado enquanto -Validate roda (ex.: procurando a partida)
        [string[]] $Choices,         # lista de escolha, ex.: idiomas ('texto|detalhe'); o resultado vem em .Choice
        [int] $ChoiceIndex = 0
    )
    $ui = $Script:KitUi
    $form = New-Object System.Windows.Forms.Form
    $form.Text = $Title; $form.BackColor = $ui.Bg; $form.ForeColor = $ui.Text
    $form.FormBorderStyle = 'FixedSingle'; $form.MaximizeBox = $false; $form.MinimizeBox = $false
    $form.StartPosition = 'CenterScreen'; $form.TopMost = $true; $form.ShowInTaskbar = $false
    $form.AutoSize = $true; $form.AutoSizeMode = 'GrowAndShrink'; $form.Padding = New-Object System.Windows.Forms.Padding(28, 24, 28, 22)
    $form.Font = New-KitFont 10; $form.AutoScaleMode = 'Dpi'
    if ($IconPath -and (Test-Path -LiteralPath $IconPath)) { try { $form.Icon = New-Object System.Drawing.Icon($IconPath) } catch { } }
    $form.Add_HandleCreated({
        param($s, $e)
        $one = 1; $round = 2; $bg = 0x00181412  # BGR de (18, 20, 24)
        [void][Bo1KitUi.Native]::DwmSetWindowAttribute($s.Handle, 20, [ref]$one, 4)    # barra de título escura
        [void][Bo1KitUi.Native]::DwmSetWindowAttribute($s.Handle, 33, [ref]$round, 4)  # cantos arredondados
        [void][Bo1KitUi.Native]::DwmSetWindowAttribute($s.Handle, 35, [ref]$bg, 4)     # cor da barra = fundo
    })

    $stack = New-Object System.Windows.Forms.FlowLayoutPanel
    $stack.FlowDirection = 'TopDown'; $stack.WrapContents = $false; $stack.AutoSize = $true; $stack.AutoSizeMode = 'GrowAndShrink'
    $stack.BackColor = $ui.Bg; $stack.Margin = New-Object System.Windows.Forms.Padding(0)
    # A margem interna do Form só vale para controles ancorados: posiciona o conteúdo à mão
    $stack.Location = New-Object System.Drawing.Point($form.Padding.Left, $form.Padding.Top)
    $form.Controls.Add($stack)

    # Cabeçalho: ícone do kit + título
    $head = New-Object System.Windows.Forms.FlowLayoutPanel
    $head.AutoSize = $true; $head.WrapContents = $false; $head.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 6)
    $iconPng = if ($IconPath) { [IO.Path]::ChangeExtension($IconPath, '.png') } else { $null }
    if ($iconPng -and (Test-Path -LiteralPath $iconPng)) {
        $pic = New-Object System.Windows.Forms.PictureBox
        $pic.Image = [System.Drawing.Image]::FromFile($iconPng); $pic.SizeMode = 'Zoom'
        $pic.Size = New-Object System.Drawing.Size(36, 36); $pic.Margin = New-Object System.Windows.Forms.Padding(0, 0, 12, 0)
        $head.Controls.Add($pic)
    }
    $h = New-KitLabel $Heading (New-KitFont 15 'Bold' 'Segoe UI Semibold') $ui.Text
    $h.MaximumSize = New-Object System.Drawing.Size(($ui.Width - 48), 0); $h.Margin = New-Object System.Windows.Forms.Padding(0, 4, 0, 0)
    $head.Controls.Add($h); $stack.Controls.Add($head)

    if ($Text) { $stack.Controls.Add((New-KitLabel $Text (New-KitFont 10) $ui.Muted 4 4)) }
    if ($Big) {
        $bigLabel = New-KitLabel $Big (New-KitFont 26 'Bold' 'Segoe UI Semibold') $ui.Text 10 6
        $stack.Controls.Add($bigLabel)
    }

    $box = $null
    if ($PSBoundParameters.ContainsKey('InputText')) {
        $fieldArgs = @{}
        foreach ($k in 'InputText', 'Placeholder', 'InputSize', 'InputLabel', 'Chips', 'ChipsDetail', 'ChipRemove', 'ChipRemoveTip', 'PasteButton', 'PasteLabel', 'PasteFilter') {
            if ($PSBoundParameters.ContainsKey($k)) { $fieldArgs[$k] = $PSBoundParameters[$k] }
        }
        $field = New-KitInputField @fieldArgs
        foreach ($c in $field.Controls) { $stack.Controls.Add($c) }
        $box = $field.Box
    }
    # Lista de escolha (select próprio, no tema): escala para quantas opções forem precisas, com rolagem
    $choiceBox = $null
    if ($Choices) {
        $choiceBox = New-Object Bo1KitUi.KitSelect
        $choiceBox.Size = New-Object System.Drawing.Size($ui.Width, $ui.Control); $choiceBox.Margin = New-Object System.Windows.Forms.Padding(0, 16, 0, 0)
        $choiceBox.Font = New-KitFont 11.5; $choiceBox.Items = [string[]]$Choices
        $choiceBox.SelectedIndex = [Math]::Max(0, [Math]::Min($ChoiceIndex, $Choices.Count - 1))
        $stack.Controls.Add($choiceBox)
    }
    $errorLabel = New-KitLabel '' (New-KitFont 9.5) $ui.Error 6 0
    $errorLabel.Visible = $false
    $stack.Controls.Add($errorLabel)

    if ($Hint) { $stack.Controls.Add((New-KitLabel $Hint (New-KitFont 9) $ui.Muted 10 0)) }
    if ($Details) { $stack.Controls.Add((New-KitLabel $Details (New-KitFont 9) $ui.Muted 10 0)) }
    $check = $null
    if ($Checkbox) {
        $check = New-Object System.Windows.Forms.CheckBox
        $check.Text = $Checkbox; $check.AutoSize = $true; $check.ForeColor = $ui.Text; $check.Font = New-KitFont 10
        $check.Margin = New-Object System.Windows.Forms.Padding(0, 14, 0, 0)
        $stack.Controls.Add($check)
    }
    if ($Link) {
        $parts = $Link -split '\|', 2
        $ll = New-Object System.Windows.Forms.LinkLabel
        $ll.Text = $parts[0]; $ll.AutoSize = $true; $ll.Font = New-KitFont 9.5; $ll.Margin = New-Object System.Windows.Forms.Padding(0, 10, 0, 0)
        $ll.LinkColor = $ui.AccentHi; $ll.ActiveLinkColor = $ui.Text; $ll.VisitedLinkColor = $ui.AccentHi
        $url = $parts[1]; $ll.Add_LinkClicked({ Start-Process $url }.GetNewClosure())
        $stack.Controls.Add($ll)
    }

    # Rodapé: botões à direita, o primeiro é o principal
    $footer = New-Object System.Windows.Forms.FlowLayoutPanel
    $footer.FlowDirection = 'RightToLeft'; $footer.AutoSize = $false; $footer.WrapContents = $false
    $footer.Size = New-Object System.Drawing.Size($ui.Width, $ui.Control); $footer.Margin = New-Object System.Windows.Forms.Padding(0, 22, 0, 0)
    $state = @{ Button = $null; Index = $null }
    for ($i = 0; $i -lt $Buttons.Count; $i++) {
        $b = New-KitButton $Buttons[$i] ($i -eq 0)
        $label = $Buttons[$i]; $index = $i
        $b.Add_Click({
            if ($index -eq 0 -and $Validate -and $box) {
                if ($Busy) {
                    $errorLabel.ForeColor = $ui.Muted; $errorLabel.Text = $Busy; $errorLabel.Visible = $true
                    $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor; [System.Windows.Forms.Application]::DoEvents()
                }
                $err = & $Validate $box.Text
                $form.Cursor = [System.Windows.Forms.Cursors]::Default
                if ($err) { $errorLabel.ForeColor = $ui.Error; $errorLabel.Text = $err; $errorLabel.Visible = $true; $box.Focus() | Out-Null; return }
            }
            $state.Button = $label; $state.Index = $index; $form.Close()
        }.GetNewClosure())
        if ($i -eq 0) { $form.AcceptButton = $b }
        if ($i -eq $Buttons.Count - 1 -and $Buttons.Count -gt 1) { $form.CancelButton = $b }
        $footer.Controls.Add($b)
    }
    # RightToLeft inverte a ordem: o principal fica mais à direita
    $stack.Controls.Add($footer)
    $form.Add_Shown({ $form.Activate(); if ($box) { $box.Focus() | Out-Null; $box.SelectionStart = $box.Text.Length } elseif ($choiceBox) { $choiceBox.Focus() | Out-Null } }.GetNewClosure())

    [void]$form.ShowDialog()
    $result = @{ Button = $state.Button; Index = $state.Index; Input = $(if ($box) { $box.Text.Trim() } else { $null })
        Checked = $(if ($check) { $check.Checked } else { $false }); Choice = $(if ($choiceBox) { $choiceBox.SelectedIndex } else { $null }) }
    $form.Dispose()
    return $result
}

function Show-KitHub {
    # Painel único do kit (F6 no jogo): abas com páginas. Cada aba é @{ Name = 'Online'; Build = { param($page) ... } }:
    # o Build empilha controles na página (FlowLayoutPanel, largura $Script:KitUi.Width). $Script:KitHubForm fecha o painel.
    param(
        [string] $Title = 'Black Ops Split-Screen Kit',
        [Parameter(Mandatory)] [string] $Heading,
        [Parameter(Mandatory)] [object[]] $Tabs,
        [int] $Tab = 0,
        [string] $IconPath,
        [string] $CloseLabel = 'Close'
    )
    $ui = $Script:KitUi
    $form = New-Object System.Windows.Forms.Form
    $form.Text = $Title; $form.BackColor = $ui.Bg; $form.ForeColor = $ui.Text
    $form.FormBorderStyle = 'FixedSingle'; $form.MaximizeBox = $false; $form.MinimizeBox = $false
    $form.StartPosition = 'CenterScreen'; $form.TopMost = $true; $form.ShowInTaskbar = $false; $form.KeyPreview = $true
    $form.AutoSize = $true; $form.AutoSizeMode = 'GrowAndShrink'; $form.Padding = New-Object System.Windows.Forms.Padding(28, 14, 28, 22)
    $form.Font = New-KitFont 10; $form.AutoScaleMode = 'Dpi'
    if ($IconPath -and (Test-Path -LiteralPath $IconPath)) { try { $form.Icon = New-Object System.Drawing.Icon($IconPath) } catch { } }
    $form.Add_HandleCreated({
        param($s, $e)
        $one = 1; $round = 2; $bg = 0x00181412
        [void][Bo1KitUi.Native]::DwmSetWindowAttribute($s.Handle, 20, [ref]$one, 4)
        [void][Bo1KitUi.Native]::DwmSetWindowAttribute($s.Handle, 33, [ref]$round, 4)
        [void][Bo1KitUi.Native]::DwmSetWindowAttribute($s.Handle, 35, [ref]$bg, 4)
    })
    $Script:KitHubForm = $form

    $stack = New-Object System.Windows.Forms.FlowLayoutPanel
    $stack.FlowDirection = 'TopDown'; $stack.WrapContents = $false; $stack.AutoSize = $true; $stack.AutoSizeMode = 'GrowAndShrink'
    $stack.BackColor = $ui.Bg; $stack.Margin = New-Object System.Windows.Forms.Padding(0)
    $stack.Location = New-Object System.Drawing.Point($form.Padding.Left, $form.Padding.Top)
    $form.Controls.Add($stack)

    # O título da janela já diz o nome do kit (com o ícone): sem cabeçalho repetido, as abas abrem o conteúdo
    $tabBar = New-Object Bo1KitUi.KitTabs
    $tabBar.Size = New-Object System.Drawing.Size($ui.Width, 38); $tabBar.BackColor = $ui.Bg
    $tabBar.Font = New-KitFont 10.5 'Bold'; $tabBar.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 10)
    $tabBar.Items = [string[]]@($Tabs | ForEach-Object { $_.Name })
    $stack.Controls.Add($tabBar)

    # Páginas: todas com a altura da maior, para o painel não mudar de tamanho ao trocar de aba
    $host_ = New-Object System.Windows.Forms.Panel
    $host_.BackColor = $ui.Bg; $host_.Margin = New-Object System.Windows.Forms.Padding(0)
    $pages = @()
    foreach ($t in $Tabs) {
        $page = New-Object System.Windows.Forms.FlowLayoutPanel
        $page.FlowDirection = 'TopDown'; $page.WrapContents = $false; $page.AutoSize = $true; $page.AutoSizeMode = 'GrowAndShrink'
        $page.BackColor = $ui.Bg; $page.Margin = New-Object System.Windows.Forms.Padding(0); $page.Location = New-Object System.Drawing.Point(0, 0)
        & $t.Build $page
        $page.Visible = $false
        $host_.Controls.Add($page); $pages += $page
    }
    $maxH = ($pages | ForEach-Object { $_.GetPreferredSize([System.Drawing.Size]::Empty).Height } | Measure-Object -Maximum).Maximum
    $host_.Size = New-Object System.Drawing.Size($ui.Width, [int]$maxH)
    $stack.Controls.Add($host_)

    $footer = New-Object System.Windows.Forms.FlowLayoutPanel
    $footer.FlowDirection = 'RightToLeft'; $footer.AutoSize = $false; $footer.WrapContents = $false
    $footer.Size = New-Object System.Drawing.Size($ui.Width, $ui.Control); $footer.Margin = New-Object System.Windows.Forms.Padding(0, 18, 0, 0)
    $close = New-KitButton $CloseLabel $false
    $close.Add_Click({ $form.Close() }.GetNewClosure())
    $footer.Controls.Add($close); $form.CancelButton = $close
    $stack.Controls.Add($footer)

    $show = {
        param($i)
        for ($k = 0; $k -lt $pages.Count; $k++) { $pages[$k].Visible = ($k -eq $i) }
        $form.AcceptButton = $pages[$i].Tag
        $first = $pages[$i].Controls | Where-Object { $_.Tag -eq 'focus' } | Select-Object -First 1
        if ($first) { $first.Focus() | Out-Null }
    }.GetNewClosure()
    $tabBar.Add_SelectedIndexChanged({ & $show $tabBar.SelectedIndex }.GetNewClosure())
    # Ctrl+Tab troca de aba
    $form.Add_KeyDown({
        param($s, $e)
        if ($e.Control -and $e.KeyCode -eq 'Tab') { $tabBar.SelectedIndex = ($tabBar.SelectedIndex + $(if ($e.Shift) { $pages.Count - 1 } else { 1 })) % $pages.Count; $e.Handled = $true }
    }.GetNewClosure())
    $tabBar.SelectedIndex = [Math]::Max(0, [Math]::Min($Tab, $pages.Count - 1))
    $form.Add_Shown({ $form.Activate(); & $show $tabBar.SelectedIndex }.GetNewClosure())
    [void]$form.ShowDialog()
    $form.Dispose()
    $Script:KitHubForm = $null
}

# ---- Peças do painel (mesmo vocabulário em todas as abas)

function New-KitSectionTitle([string] $text, [int] $top = 8) {
    $l = New-KitLabel $text (New-KitFont 11 'Bold' 'Segoe UI Semibold') $Script:KitUi.Text $top 0
    return $l
}

function New-KitDivider([int] $top = 18, [int] $bottom = 14) {
    $d = New-Object System.Windows.Forms.Panel
    $d.Size = New-Object System.Drawing.Size($Script:KitUi.Width, 1); $d.BackColor = $Script:KitUi.Border
    $d.Margin = New-Object System.Windows.Forms.Padding(0, $top, 0, $bottom)
    return $d
}

function New-KitRow([int] $height, [int] $top = 0) {
    # Linha de largura total com dois lados: Left (encosta à esquerda) e Right (encosta à direita), centrados na altura
    $row = New-Object System.Windows.Forms.TableLayoutPanel
    $row.ColumnCount = 2; $row.RowCount = 1
    [void]$row.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    [void]$row.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('AutoSize')))
    [void]$row.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', $height)))
    $row.Size = New-Object System.Drawing.Size($Script:KitUi.Width, $height)
    $row.Margin = New-Object System.Windows.Forms.Padding(0, $top, 0, 0); $row.BackColor = $Script:KitUi.Bg
    return $row
}

function New-KitActionRow([string] $title, [string] $text, $button) {
    # Linha de ação: título + explicação à esquerda, botão à direita
    $row = New-KitRow 76
    $left = New-Object System.Windows.Forms.FlowLayoutPanel
    $left.FlowDirection = 'TopDown'; $left.WrapContents = $false; $left.AutoSize = $true; $left.Anchor = 'Left'
    $left.Margin = New-Object System.Windows.Forms.Padding(0); $left.BackColor = $Script:KitUi.Bg
    $t = New-KitLabel $title (New-KitFont 10.5 'Bold' 'Segoe UI Semibold') $Script:KitUi.Text 0 0
    $d = New-KitLabel $text (New-KitFont 9) $Script:KitUi.Muted 3 0
    $d.MaximumSize = New-Object System.Drawing.Size(($Script:KitUi.Width - $button.Width - 28), 0)
    $left.Controls.Add($t); $left.Controls.Add($d)
    $button.Anchor = 'Right'; $button.Margin = New-Object System.Windows.Forms.Padding(12, 0, 0, 0)
    $row.Controls.Add($left, 0, 0); $row.Controls.Add($button, 1, 0)
    return $row
}
