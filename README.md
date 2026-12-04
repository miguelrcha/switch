<p align="center">
  <img src="docs/icon.png" width="128" alt="Ícone do Switch">
</p>

<h1 align="center">Switch</h1>

<p align="center">
  Alt+Tab no estilo Windows para o macOS: segure <b>⌘</b>, aperte <b>⇥</b> e veja todas as janelas abertas com miniatura.
</p>

---

O ⌘⇥ padrão do macOS troca de **app**. O Switch troca de **janela**, como no Windows: aparece um painel no meio da tela com a prévia de cada janela, e é só soltar o ⌘ para ir para a escolhida.

É um app de barra de menu, leve e sem configuração.

## Atalhos

| Atalho | O que faz |
| --- | --- |
| **⌘ ⇥** | Abre o seletor / vai para a próxima janela |
| **⌘ ⇧ ⇥** | Volta para a janela anterior |
| **← →** | Navega entre as janelas |
| **Soltar ⌘** | Troca para a janela selecionada |
| **Esc** | Cancela |

Também dá para clicar numa miniatura. Um ⌘⇥ rápido troca direto para a última janela, sem mostrar o painel.

## Instalação

1. Baixe o **Switch.zip** em [Releases](../../releases/latest) e mova o **Switch.app** para a pasta **Aplicativos**.
2. Abra o app. Como ele não é notarizado pela Apple, na primeira vez clique com o botão direito → **Abrir** (ou rode `xattr -dr com.apple.quarantine /Applications/Switch.app`).
3. Siga a tela de boas-vindas e libere as permissões:

<p align="center">
  <img src="docs/onboarding.png" width="420" alt="Tela de boas-vindas">
</p>

| Permissão | Para quê |
| --- | --- |
| **Acessibilidade** | Necessária: captura o ⌘⇥ e traz a janela para frente |
| **Gravação de tela** | Opcional: gera as miniaturas (sem ela, aparece o ícone do app) |

Enquanto o Switch está aberto, ele desliga o ⌘⇥ nativo do macOS. Ao sair pelo menu, o atalho do sistema volta.

Requer **macOS 14 (Sonoma)** ou mais novo. Funciona em Apple Silicon e Intel.

## Compilar

Não precisa de projeto do Xcode: é um Swift Package.

```sh
git clone https://github.com/miguelrcha/switch.git
cd switch
./instalar.sh     # compila, instala em /Applications/Switch.app e abre
./release.sh      # gera dist/Switch.zip (universal) para publicar
```

Para editar no Xcode, abra o `Package.swift`.

## Como funciona

| Arquivo | Papel |
| --- | --- |
| `HotkeyTap.swift` | Event tap global que captura ⌘⇥, setas, Esc e a soltura do ⌘ |
| `WindowList.swift` | Lista as janelas (CGWindowList + Acessibilidade) e foca a escolhida |
| `Thumbnails.swift` | Tira as miniaturas com ScreenCaptureKit |
| `SwitcherController.swift` / `SwitcherView.swift` | Painel flutuante em SwiftUI |
| `StatusMenu.swift` | Ícone e menu da barra |
| `Onboarding.swift` | Tela de boas-vindas com as permissões |

## Limitações

- Mostra só as janelas da área de trabalho (Space) atual; janelas minimizadas ficam de fora.
- Usa APIs privadas do macOS (`_AXUIElementGetWindow` e `CGSSetSymbolicHotKeyEnabled`), por isso não vai para a App Store.

## Licença

[MIT](LICENSE) © 2026 Miguel Rocha
