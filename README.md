# 🎮 Black Ops com tela dividida

Com isto, duas pessoas jogam Black Ops no mesmo computador.
A tela fica dividida em duas: uma metade para cada um. 🧑‍🤝‍🧑

---

## ✋ Antes de começar

Você precisa de 3 coisas:

1. 💻 Um computador com Windows.
2. 🕹️ O jogo **Call of Duty: Black Ops** instalado no **Steam**.
3. 🎮🎮 Dois controles (de Xbox é o mais fácil).

Tem as 3? Então vamos! 🚀

---

## 📦 Passo 1: pegar a caixinha

1. Aperte o botão verde **Code** aqui em cima.
2. Aperte **Download ZIP**.
3. Um arquivo vai baixar. Ele é uma caixinha fechada. 📦

## 📂 Passo 2: abrir a caixinha

1. Ache o arquivo que baixou (ele está na pasta **Downloads**).
2. Clique nele com o **botão direito** do mouse. 🖱️
3. Aperte **Extrair tudo**.
4. Aperte **Extrair**.
5. Uma pasta nova abre. Pronto, a caixinha está aberta! 🎉

## 🪄 Passo 3: apertar o botão mágico

1. Dentro da pasta, ache o arquivo **install** (com uma engrenagem ⚙️).
2. Clique **duas vezes** nele.
3. Se aparecer uma tela azul dizendo "o Windows protegeu o computador":
   aperte **Mais informações** e depois **Executar assim mesmo**.
4. Uma janela preta abre e escreve várias coisas. Pode deixar ela trabalhar. ⏳
5. Se ela perguntar se pode fechar o Steam, aperte a tecla **S** e depois **Enter**.
6. Quando aparecer **"Pronto"** em verde ✅, aperte qualquer tecla. A janela fecha.

## 🎮 Passo 4: ligar os controles

1. Ligue os **dois controles** no computador.
2. O primeiro controle é o **jogador 1**. O segundo é o **jogador 2**.

## ▶️ Passo 5: abrir o jogo

1. Olhe na **Área de Trabalho** (a tela com os ícones).
2. Tem um ícone novo: uma caveira 💀 com uma bolinha vermelha 🔴.
3. Clique duas vezes em **Black Ops Zumbis** 🧟 (ou **Black Ops Multiplayer** 🔫).
4. Na primeira vez, o Windows pergunta se o jogo pode usar a internet. Aperte **Permitir**.

## 🧑‍🤝‍🧑 Passo 6: jogar junto

1. No menu do jogo, escolha **SPLIT SCREEN**.
2. Escolha um mapa.
3. A tela divide em duas. Cada um joga na sua metade. 🎉

**Divirta-se!** 🥳

---

## 🆘 Deu problema?

- **O controle não funciona?**
  Abra o jogo pelo ícone da Área de Trabalho (ele abre pelo Steam).
  No Steam, vá em **Configurações → Controle** e ligue o seu tipo de controle.
- **Não achou o jogo?**
  Instale o Black Ops no Steam primeiro e faça o **Passo 3** de novo.
- **Trocou de monitor ou de computador?**
  Faça o **Passo 3** de novo. Ele arruma tudo sozinho.
- **Quer tirar tudo?**
  Clique duas vezes em **uninstall** 🧹. O jogo do Steam não é apagado.

---

## 🌍 Jogar com alguém em outra casa

1. Os dois fazem os passos **1 a 3**, cada um no seu computador.
2. Um abre o jogo e escolhe **HOST MATCH** (é quem "faz a festa"). 🏠
3. O outro abre o jogo e escolhe **SERVER BROWSER** e entra na festa. 🚪
4. Os dois precisam ter **a mesma caixinha** (o mesmo download).

**Usando a mesma conta do Steam nos dois computadores?**
Num deles, abra o jogo pelo **Menu Iniciar → Black Ops (OpenBLOPS)**, não pelo ícone da Área de Trabalho.
O Steam só deixa um computador por vez abrir jogo pela mesma conta. 😉

---

<details>
<summary>🧑‍🔧 Para adultos: detalhes técnicos</summary>

- Instala o [OpenBLOPS-NX](https://github.com/HDErick/OpenBLOPS-NX) (Black Ops 1 nativo, GPL-3.0) em
  `%LOCALAPPDATA%\OpenBLOPS-BO1`. As pastas `main` e `zone` são links para a pasta do jogo, que não é copiada nem alterada.
- Tela cheia na resolução e nos Hz do monitor principal, FPS limitado aos Hz. Para escolher:
  `install.ps1 -Resolution 2560x1440 -Refresh 144`. Jogo em outra pasta: `-GameDir "D:\...\Call of Duty Black Ops"`.
  Sem mexer no Steam: `-NoSteam`.
- Ícone e logo de split-screen são gerados na hora a partir do ícone do `BlackOps.exe` e das imagens que o Steam já tem
  do jogo. Nenhuma arte do jogo está neste repositório.
- Adiciona os dois executáveis ao Steam como jogos fora da Steam (capa, logo, ícone) e faz backup do `shortcuts.vdf` em
  `backup\`. Fecha e reabre o Steam para isso.
- `uninstall.ps1` desfaz tudo; mantém `players\` (configurações e progresso), a menos que use `-RemoveSaves`.
- Split-screen: zumbis e mapas de multiplayer, não campanha; experimental no OpenBLOPS. Online: HOST MATCH / SERVER
  BROWSER, ou VPN de rede local (Radmin) e `connect <IP>:3074` no console.
- `bin\` tem os executáveis compilados; `VERSION.txt` diz o commit e o SHA-256 de cada um. Todos que jogam online juntos
  precisam da mesma versão. Para recompilar: `build-from-source.ps1` (VS 2022 Build Tools com C++, git).
- O OpenBLOPS-NX é um projeto da comunidade, sem ligação com a Activision. Black Ops é marca da Activision; cada pessoa
  precisa da própria cópia do jogo.

</details>
