# Black Ops 1 Split-Screen Kit

Instala o [OpenBLOPS-NX](https://github.com/HDErick/OpenBLOPS-NX) (Black Ops 1 nativo para Windows, com split-screen local)
em cima do **seu** Black Ops de PC do Steam. O kit não traz nenhum arquivo do jogo: usa a pasta que já está instalada.

## Instalar

1. Instale o **Call of Duty: Black Ops** pelo Steam (com os DLCs que tiver).
2. Extraia este kit numa pasta qualquer e dê dois cliques em **`install.bat`**.
3. Se o Steam estiver aberto, ele pergunta se pode fechá-lo por alguns segundos (para salvar os atalhos) e abre de novo.

O instalador:

- acha o jogo pelo Steam (ou use `install.ps1 -GameDir "D:\...\Call of Duty Black Ops"`);
- instala em `%LOCALAPPDATA%\OpenBLOPS-BO1` e liga as pastas `main` e `zone` do jogo, sem copiar nem alterar nada nelas;
- abre em tela cheia na resolução e nos Hz do monitor principal, com o FPS limitado aos Hz
  (`-Resolution 2560x1440 -Refresh 144` para escolher);
- gera ícone e logo com um selo de split-screen a partir do ícone do `BlackOps.exe` e das imagens que o Steam já tem do jogo;
- cria os atalhos:
  - **Área de Trabalho → Black Ops Zumbis / Black Ops Multiplayer**: abrem pelo Steam (controles do Steam Input funcionam);
  - **Menu Iniciar → Black Ops (OpenBLOPS)**: abrem direto, sem Steam;
- adiciona os dois ao Steam (biblioteca) com capa, ícone e logo. Faz backup do `shortcuts.vdf` em `backup\`.

Na primeira vez que o jogo abre, o Windows pergunta se o `openblops.exe` pode usar a rede (Firewall). Clique em
**Permitir** para jogar online; para jogar só no split-screen local, tanto faz.

Rodar de novo atualiza tudo (por exemplo, depois de trocar de monitor). `uninstall.bat` remove o que foi criado;
as configurações e o progresso (`players\`) ficam, a menos que use `uninstall.ps1 -RemoveSaves`.

## Jogar

- **Split-screen**: ligue 2 controles e escolha **SPLIT SCREEN** no menu de Zumbis ou do Multiplayer.
  O jogador 2 usa o segundo controle. Funciona em zumbis e nos mapas de multiplayer, não na campanha. É experimental.
- **Controles**: controle de Xbox funciona direto. Para PlayStation/Switch, abra pelo atalho do Steam e ligue o
  Steam Input em *Configurações → Controle*; a disposição fica em *Gerenciar → Disposição do controle* ou Shift+Tab.
- **Online (cada um no seu PC)**: um cria a partida em **HOST MATCH - ZOMBIES** ou **HOST MATCH** (pode ter senha), o outro
  entra pelo **SERVER BROWSER**. Se não achar, use uma VPN de rede local (Radmin VPN, por exemplo) e no console:
  `connect <IP do host>:3074`. **Todos precisam da mesma versão** (veja `VERSION.txt`).

### Mesma conta Steam em dois PCs da casa

Pode instalar o jogo pela sua conta em cada computador seu e rodar este kit em cada um. O OpenBLOPS não consulta o Steam
durante o jogo, mas o Steam só deixa um computador por vez abrir jogos pela mesma conta: num deles, abra pelo
**Menu Iniciar** (direto), não pelo Steam.

## Versão e código

`bin\` tem os executáveis compilados do OpenBLOPS-NX (GPL-3.0, licença em `bin\LICENSE-OpenBLOPS-GPL3.txt`);
`VERSION.txt` diz o commit exato e o SHA-256 de cada um. Para recompilar a partir do código
(Visual Studio 2022 Build Tools com C++, e git): `build-from-source.ps1` (opcional `-Commit <hash>`).

## Arquivos

| Arquivo | Para quê |
|---|---|
| `install.bat` / `install.ps1` | instala ou atualiza |
| `uninstall.bat` / `uninstall.ps1` | remove |
| `build-from-source.ps1` | recompila `bin\` a partir do código |
| `tools\Kit.cs` | monitor, ícone, arte e `shortcuts.vdf` do Steam (compilado na hora pelo PowerShell) |
| `tools\common.ps1` | funções comuns |

O OpenBLOPS-NX é um projeto da comunidade, sem ligação com a Activision. Black Ops é marca da Activision; você precisa da
sua própria cópia do jogo.
