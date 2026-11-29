# 🎮 Black Ops Split-Screen Kit

[English](README.md) · **Português (Brasil)**

**Tela dividida local no Call of Duty: Black Ops para PC: dois jogadores, dois controles, uma tela.**

<img src="docs/img/steam-page.jpg" alt="O jogo na biblioteca do Steam, com a logo do Black Ops e o selo SPLIT-SCREEN" width="100%">

A versão de Xbox 360 do Black Ops tinha tela dividida; a de PC nunca teve. Este kit instala o
[OpenBLOPS-NX](https://github.com/HDErick/OpenBLOPS-NX), uma reconstrução do Black Ops feita pela comunidade que roda nativo
no Windows e tem tela dividida local, em cima da cópia que você já tem no Steam. Um único instalador deixa o jogo em tela
cheia na resolução e na taxa de atualização do seu monitor, adiciona o jogo à biblioteca do Steam e cria os atalhos.

**Conteúdo:** [Requisitos](#-requisitos) ·
[Instalação](#-instalação) ·
[O Windows bloqueou o instalador](#-o-windows-bloqueou-o-instalador) ·
[Jogar em tela dividida](#-jogar-em-tela-dividida) ·
[Solução de problemas](#-solução-de-problemas) ·
[Jogar online](#-jogar-online) ·
[Avançado](#-avançado)

---

## ✅ Requisitos

- 💻 Windows 10 ou 11.
- 🕹️ [Call of Duty: Black Ops](https://store.steampowered.com/app/42700/?l=brazilian) instalado pelo
  [Steam](https://store.steampowered.com/about/?l=brazilian). Os pacotes de mapas de zumbis (DLC) funcionam, se você tiver.
- 🎮 Dois controles. Controles de Xbox funcionam direto
  ([como ligar um](https://support.xbox.com/pt-BR/help/hardware-network/controller/connect-xbox-wireless-controller-to-pc)).

---

## 📥 Instalação

### 1. Baixar e extrair

[![Baixar ZIP](https://img.shields.io/badge/Baixar-ZIP-2ea44f?style=for-the-badge&logo=github)](https://github.com/murilomattioli/bo1-splitscreen-kit/releases/latest/download/bo1-splitscreen-kit.zip)

O botão sempre baixa a versão mais recente ([todas as versões](https://github.com/murilomattioli/bo1-splitscreen-kit/releases)).

Clique com o botão direito no ZIP → **Extrair Tudo** ([ajuda](https://support.microsoft.com/pt-br/windows/zip-and-unzip-files-8d28fa72-f2f9-712f-67df-f80cf89fd4e5)).

### 2. Rodar o instalador

Clique duas vezes em **`install`** na pasta extraída. Se o Steam estiver aberto, o instalador pede para fechá-lo por um
instante: digite **`S`** e aperte **`Enter`**. Quando aparecer **Pronto**, aperte qualquer tecla.

<img src="docs/img/installer.png" alt="A janela do instalador depois de uma instalação concluída" width="760">

> Se o Windows mostrar *"O Windows protegeu o computador"*, clique em **Mais informações** → **Executar assim mesmo**.
> Se ele disser *"O controle inteligente de aplicativos bloqueou um aplicativo"*, veja [O Windows bloqueou o instalador](#-o-windows-bloqueou-o-instalador).

### 3. Abrir o jogo

Use os atalhos novos na Área de Trabalho ou no Menu Iniciar, ou ache o jogo na biblioteca do Steam:

<img src="docs/img/shortcuts.png" alt="Atalhos Black Ops Multiplayer e Black Ops Zumbis" height="120"> &nbsp;
<img src="docs/img/steam-library.png" alt="Os dois jogos na biblioteca do Steam" width="420">

Na primeira vez, o Firewall do Windows pergunta sobre o acesso à rede. Clique em **Permitir** (necessário para jogar online).

<img src="docs/img/firewall.png" alt="Pedido do Firewall do Windows para o openblops.exe" width="320">

### 4. Atualizações

Os atalhos abrem primeiro um pequeno iniciador. Quando sai uma versão nova do kit, ele pergunta se quer atualizar:
responda **Sim** e o jogo abre logo em seguida. Sem internet, o jogo só abre. Instalações anteriores à v1.2.0 precisam
rodar o `install` mais uma vez para ganhar o iniciador.

---

## 🔒 O Windows bloqueou o instalador

Se o Windows disser **"O controle inteligente de aplicativos bloqueou um aplicativo"**, o **Controle inteligente de
aplicativos** do Windows 11 está ligado. Ele bloqueia programas sem assinatura digital, e isso inclui este kit e o jogo.
Ele não tem exceção por programa, então precisa ficar desligado para jogar. O antivírus do Windows (Microsoft Defender)
continua ligado.

1. Aperte **`Win`+`R`**, cole a linha abaixo e aperte **`Enter`**. Ela abre a tela do Controle inteligente de aplicativos.

   ```text
   windowsdefender://smartapp
   ```

   (Ou: **Segurança do Windows** → **Controle de aplicativos e do navegador** → **Configurações do Controle inteligente
   de aplicativos**.)
2. Escolha **Desativado** e confirme se o Windows perguntar.

   <img src="docs/img/smart-app-control.png" alt="Tela do Controle inteligente de aplicativos com a opção Desativado destacada" width="440">
3. Rode o **`install`** de novo.

> No Windows 11 atualizado desde abril de 2026, dá para religar depois na mesma tela, mas o jogo não abre enquanto ele
> estiver ligado. Em versões mais antigas, desligar não tem volta sem reinstalar o Windows
> ([detalhes](https://blog.topedia.com/posts/smart-app-control-in-windows-11-can-now-be-re-enabled-without-reinstalling)).

Se o instalador chegar a rodar com o Controle inteligente ligado, ele mostra estes passos e abre a tela para você.

---

## 🧟 Jogar em tela dividida

1. Ligue **dois controles**: o primeiro é o jogador 1, o segundo é o jogador 2.
2. Abra **Black Ops Zumbis** → **ZOMBIES** → **SPLIT SCREEN** e escolha um mapa.

<img src="docs/img/zombies-menu.jpg" alt="Menu de zumbis com a opção SPLIT SCREEN destacada" width="480">

> A tela dividida funciona nos mapas de **zumbis** e de **multiplayer**, não na campanha, e é marcada como experimental no
> OpenBLOPS-NX.

---

## 🆘 Solução de problemas

<details>
<summary><b>🎮 Um controle não responde</b></summary>

- **Controle de Xbox:** tente outra porta USB ou siga o
  [guia do Xbox](https://support.xbox.com/pt-BR/help/hardware-network/controller/connect-xbox-wireless-controller-to-pc).
- **Controles de PlayStation, Switch ou outros:** abra pelo atalho da **Área de Trabalho** (ele inicia o jogo pelo Steam).
  No Steam, abra **Configurações → Controle** e ative o suporte ao seu tipo de controle. Para trocar os botões, clique com o
  botão direito no jogo na biblioteca → **Gerenciar → Disposição do controle** (*Controller layout*), ou aperte
  **`Shift`+`Tab`** dentro do jogo.

</details>

<details>
<summary><b>🔍 O instalador não acha o jogo</b></summary>

O instalador procura o jogo em todos os discos, nas bibliotecas do Steam daquele PC e nas pastas comuns do Steam. Se
mesmo assim não achar, abre uma janela: escolha a pasta **Call of Duty Black Ops** (a que tem o `BlackOps.exe`) ou qualquer
pasta acima dela, como `steamapps\common`.

Confira antes se o [Black Ops está instalado pelo Steam](https://store.steampowered.com/app/42700/?l=brazilian).

Para pular a busca, abra o **PowerShell** na pasta do kit e indique a pasta do jogo (troque pelo seu caminho):

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -GameDir "<pasta do jogo>"
```

</details>

<details>
<summary><b>🖥️ Resolução ou taxa de atualização errada (ou monitor novo)</b></summary>

Rode o instalador de novo; ele lê o monitor principal a cada vez.

Para escolher um modo específico, abra o **PowerShell** na pasta do kit:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Resolution 2560x1440 -Refresh 144
```

</details>

<details>
<summary><b>📁 Onde ele foi instalado?</b></summary>

Cole isto na barra de endereço do Explorador de Arquivos:

```
%LOCALAPPDATA%\OpenBLOPS-BO1
```

</details>

<details>
<summary><b>🧹 Desinstalar</b></summary>

Clique duas vezes em **`uninstall`**. A sua cópia do jogo no Steam não é tocada, e as configurações e o progresso ficam.

Para apagar também as configurações e o progresso:

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1 -RemoveSaves
```

</details>

---

## 🌍 Jogar online

Cada jogador precisa do próprio PC com o kit instalado, e **todos precisam da mesma versão do kit**
(compare o [`VERSION.txt`](VERSION.txt)). A conexão é pelo IP, pela internet ou por uma rede local virtual como o
[Radmin VPN](https://www.radmin-vpn.com/). O **SERVER BROWSER** fica vazio nesta compilação: ele precisa de um servidor da
comunidade, e nenhum está configurado.

1. **Todos:** instalam o Radmin VPN e entram na mesma rede.
2. **Quem hospeda:** abre **Black Ops Zumbis** → **ZOMBIES** → **Online** → **HOST MATCH - ZOMBIES** (ou **HOST MATCH**
   no multiplayer), escolhe o mapa e inicia. Pode ignorar qualquer aviso de "directory".
3. **Os outros:** abrem o mesmo jogo, ficam no menu principal, abrem o console com a tecla **abaixo do `Esc`** (à esquerda
   do `1`; no teclado brasileiro, a das aspas `'`) e digitam o IP do Radmin de quem hospeda:

   ```text
   connect 26.0.0.1:3074
   ```

   Troque `26.0.0.1` pelo IP que o Radmin mostra ao lado do nome de quem hospeda. Se a partida tiver senha, digite antes
   `password <a senha>`.

<details>
<summary><b>🔌 Não consigo conectar</b></summary>

- Teste o Radmin no PC de quem vai entrar (troque o IP):

  ```powershell
  ping 26.0.0.1
  ```

- No PC de quem hospeda, o Firewall do Windows precisa liberar o `openblops.exe` (o **Permitir** da primeira vez que o jogo
  abriu). Use o mesmo jogo dos dois lados: zumbis com zumbis, multiplayer com multiplayer.

</details>

**Mesma conta do Steam em dois PCs:** o Steam deixa só um computador por vez abrir jogos de uma conta. No segundo PC, abra
pelo **Menu Iniciar → Black Ops (OpenBLOPS)**, que inicia o jogo direto, sem passar pelo Steam.

---

## 🔧 Avançado

<details>
<summary>O que o instalador faz, opções e como recompilar</summary>

**O que ele faz**

- Acha o Black Ops em qualquer disco (bibliotecas do Steam, depois pastas comuns do Steam; uma janela para escolher a
  pasta se as duas falharem) e instala em `%LOCALAPPDATA%\OpenBLOPS-BO1`.
  `main` e `zone` são links para a pasta do jogo, que nunca é copiada nem alterada.
- Tela cheia na resolução e na taxa de atualização do monitor principal, com o limite de FPS igual à taxa de atualização.
- Gera o ícone e a logo de tela dividida na hora da instalação, a partir do ícone do `BlackOps.exe` e da arte que o Steam já
  guarda do jogo. Nenhum arquivo do jogo fica neste repositório; `docs/img` só tem as capturas usadas aqui.
- Adiciona os dois executáveis ao Steam como jogos fora da Steam (capa, banner, logo, ícone) e antes faz backup do
  `shortcuts.vdf` em `backup\`. O Steam é fechado e reaberto para isso.
- Todos os atalhos abrem o `launch.ps1`, que consulta a release mais recente no GitHub, oferece a atualização
  (`install.ps1 -Update` troca só os arquivos do kit, sem mexer no Steam nem nos atalhos) e então abre o jogo e espera
  ele fechar. Os atalhos do Menu Iniciar abrem direto; os da Área de Trabalho abrem pelo Steam (para o Steam Input).
- Para desligar a verificação de atualização, crie um arquivo vazio chamado `noupdate` em
  `%LOCALAPPDATA%\OpenBLOPS-BO1`. O resultado das atualizações fica no `update.log`, na mesma pasta.

**Opções**

| Opção | Efeito |
|---|---|
| `-GameDir "<caminho>"` | Usa esta pasta do jogo em vez de procurar |
| `-InstallDir "<caminho>"` | Pasta de instalação (padrão `%LOCALAPPDATA%\OpenBLOPS-BO1`) |
| `-Resolution 1920x1080` | Resolução da tela cheia (padrão: monitor principal) |
| `-Refresh 165` | Taxa de atualização e limite de FPS (padrão: monitor principal) |
| `-NoSteam` | Não mexe no Steam; os atalhos da Área de Trabalho abrem direto |
| `-Yes` | Fecha o Steam sem perguntar |

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -NoSteam -Yes
```

**Recompilar os executáveis**

`bin\` tem os executáveis compilados; o [`VERSION.txt`](VERSION.txt) mostra o commit de origem, os patches do kit e o
SHA-256 de cada um. A pasta [`patches\`](patches) tem as correções do kit sobre o projeto original (hoje: entrar numa
partida de zumbis não trava mais quando as informações do host vêm sem um `com_maxclients` válido); o
`build-from-source.ps1` aplica todas, em ordem.
Para recompilar, você precisa do [Visual Studio 2022 Build Tools](https://visualstudio.microsoft.com/pt-br/downloads/) com
a carga de trabalho de C++, e do git:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-from-source.ps1
```

Use `-Commit <hash>` para compilar outro commit do projeto original. Todos que jogam online juntos precisam da mesma versão.

**Licença e créditos**

O [OpenBLOPS-NX](https://github.com/HDErick/OpenBLOPS-NX) tem licença GPL-3.0
([`bin/LICENSE-OpenBLOPS-GPL3.txt`](bin/LICENSE-OpenBLOPS-GPL3.txt)) e é um projeto da comunidade sem ligação com a
Activision. Black Ops é marca da Activision; cada jogador precisa da própria cópia do jogo.

</details>
