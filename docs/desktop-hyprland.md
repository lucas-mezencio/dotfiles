# Sessão Hyprland e Quickshell

Os módulos [`hypr`](../hypr) e [`quickshell`](../quickshell) funcionam com os pacotes do Arch. A configuração independente usa a API Lua do Hyprland e é iniciada explicitamente pelo UWSM. Instale e teste primeiro o Hyprland, depois acrescente o Quickshell. [Hyprland 0.56](https://wiki.hypr.land/0.56.0/configuring/start/) · [UWSM](https://github.com/Vladimir-csp/uwsm) · [Quickshell 0.3.2](https://quickshell.org/docs/v0.3.2/)

## Dependências

| Instalação | Pacotes |
|---|---|
| Sessão Wayland | `hyprland`, `uwsm`, `xorg-xwayland`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`, `hyprpolkitagent` |
| Bloqueio e luz noturna | `hypridle`, `hyprlock`, `hyprsunset` |
| Launcher e associações XDG | `fuzzel`, `xdg-terminal-exec`, `xdg-utils`, `xdg-user-dirs` |
| Captura e clipboard | `grim`, `slurp`, `hyprpicker`, `wl-clipboard`, `cliphist`, `gpu-screen-recorder`, `imagemagick`, `file`, `libnotify`, `jq` |
| Barra, notificações e uso do Codex | `extra/quickshell`, `ttf-jetbrains-mono-nerd`, `python` |
| Painéis | `wireplumber`, `playerctl`, `pavucontrol`, `networkmanager`, `nm-connection-editor`, `bluez`, `blueman`, `python-gobject`, `brightnessctl`, `ddcutil`, `upower`, `power-profiles-daemon` |
| Extras | `curl` para previsão, `rofimoji` e `noto-fonts-emoji` para emojis. Opcionais: `swaybg` para wallpaper, `satty` para anotar capturas, `tesseract` com `tesseract-data-por` e `tesseract-data-eng` para OCR, e `zbar` para QR. |

O Arch entrega as ferramentas de desktop pelo `pacman`. O áudio requer PipeWire e WirePlumber. Os painéis de rede e Bluetooth usam os serviços do sistema correspondentes. Se a distribuição já fornecer o serviço D-Bus de perfis de energia, use o provedor existente. [Pacote Quickshell](https://archlinux.org/packages/extra/x86_64/quickshell/) · [Portal Hyprland](https://wiki.hypr.land/0.56.0/hypr-ecosystem/xdg-desktop-portal-hyprland/)

No Arch novo, após aplicar o perfil de hardware, instale a seleção de desktop a partir da raiz do repositório. O [login gráfico](login-arch.md) pode ser instalado depois.

```sh
xargs -a system/arch/packages/desktop.txt sudo pacman -Syu --needed
```

## Primeira sessão em um usuário limpo

Na raiz do repositório, simule o Stow e aplique o módulo `hypr` deixando de fora o `xdph.conf` legado. A regra do Stow abaixo usa o caminho completo relativo ao módulo. Com o arquivo ausente, XDPH usa o seletor `hyprland-share-picker` do próprio pacote.

```sh
stow -n -v --no-folding --ignore='(^|/)xdph\.conf$' -t "$HOME" hypr
stow -v --no-folding --ignore='(^|/)xdph\.conf$' -t "$HOME" hypr
Hyprland --verify-config --config "$HOME/.config/hypr/hyprland-standalone.lua"
Hyprland --verify-config --config "$HOME/.config/hypr/hyprland-standalone-desktop.lua"
```

Use o exemplo [`xdph.conf.example`](../hypr/.config/hypr/standalone/xdph.conf.example) para editar o comportamento de seleção depois, se precisar. Para uma instalação que já tenha o módulo `hypr` dobrado por Stow, `~/.config/hypr` pode apontar para o diretório do repositório. A configuração do portal é sob o mesmo caminho nos dois ambientes. Faça a primeira instalação em um usuário limpo para usar o seletor oficial.

Inicie no TTY sem outra sessão gráfica ativa do mesmo usuário. No desktop DP-3/HDMI-A-1, passe `desktop`. Sem argumento, cada saída usa modo preferido, posição automática e escala 1.

```sh
~/.local/bin/dotfiles-hyprland desktop
```

O launcher usa `hyprland.desktop` do pacote para iniciar o watchdog `start-hyprland` com a configuração selecionada. A sessão importa o ambiente para o systemd de usuário antes dos serviços gráficos. Se usar um gerenciador de login, configure a sessão personalizada para chamar o launcher com seu caminho absoluto, usando `desktop` se quiser o perfil de dois monitores. O entrypoint `hyprland.lua` original do repositório continua sendo a entrada Omarchy.

### Hyprland

- O perfil `desktop` usa DisplayPort a 180 Hz à esquerda e HDMI a 60 Hz à direita. `Super+1…0` escolhe um dos dez workspaces do monitor em foco, com IDs 1–10 na DP-3 e 11–20 na HDMI-A-1. A barra mostra 1–10 em cada tela. Use os IDs internos para regras de janela. `Super+Tab` alterna dentro do monitor, e as combinações de vírgula/ponto, HJKL e seus modificadores preservam os atalhos pessoais. O perfil genérico usa os workspaces numéricos globais. Essa organização veio do Omarchy 4.5 e o perfil local vincula os blocos aos dois conectores deste desktop. [Perfil desktop](../hypr/.config/hypr/standalone/profiles/desktop.lua) · [Mudança no Omarchy 4.5](https://omarchy.org/news/2026/11/omarchy-4-5/)
- `Super+S` abre o scratchpad, `Super+Shift+S` envia a janela para ele e `Super+Alt+S` envia em segundo plano. `Super+Shift+Z` alterna entre os layouts nativos dwindle, scrolling e master por workspace. `Super+Shift+J` inverte a divisão em dwindle. `Super+Ctrl+Alt+K` mostra os atalhos ativos.
- `Super+Space` ou `Super+/` abre o menu e `Super+Alt+Space` vai direto à lista de aplicativos. `Super+Return` abre o terminal, `Super+Shift+Return` ou `Super+Shift+B` o navegador e `Super+Shift+F` os arquivos. O navegador é lido por `xdg-settings`, o terminal por `xdg-terminal-exec` e a pasta pelo `xdg-open`.
- `Print` abre a captura inteligente, `Shift+Print` captura todos os monitores e `Super+Print` copia uma cor. `Super+Alt+Print` inicia ou finaliza a gravação pelo portal. `Super+V` cola e `Super+Ctrl+V` abre a galeria do clipboard, com Fuzzel como alternativa. [Captura, gravação e clipboard](captura-clipboard.md)
- A sessão bloqueia aos cinco minutos, coloca as saídas em DPMS a partir de seis e solicita bloqueio antes de suspender. `Super+Ctrl+Alt+L` bloqueia na hora. Ajustes de atalhos compartilhados podem ir em [`bindings-local.lua`](../hypr/.config/hypr/bindings-local.lua), carregado depois das teclas de cada sessão. Preferências específicas da sessão independente podem ir em `~/.config/hypr/standalone-local.lua`, carregado por último.

### Quickshell

Em uma segunda passada, aplique o módulo e abra a sessão independente novamente.

```sh
stow -n -v -t "$HOME" quickshell
stow -v -t "$HOME" quickshell
systemctl --user daemon-reload
```

O Hyprland inicia `dotfiles-quickshell.service` quando o módulo está presente. A unidade é vinculada à sessão gráfica e o Quickshell rejeita duplicata do mesmo caminho de configuração. Em uma sessão independente em andamento, `systemctl --user daemon-reload` seguido de `systemctl --user start dotfiles-quickshell.service` carrega uma unidade recém-aplicada. Use apenas um servidor `org.freedesktop.Notifications` por usuário.

### Menu do desktop

O menu reúne aplicativos, aparência, ações de captura e clipboard, painéis, padrões XDG, ajuda e energia. Digite para buscar pelo nome ou função, inclusive dentro dos submenus. Use as setas ou `Ctrl+J/K` para navegar, `Enter` para selecionar e `Esc` para voltar. `Super+Ctrl+T` abre a lista de temas do módulo [`themes`](tema-e-mise.md).

O catálogo embutido fica em [`menu/Catalog.js`](../quickshell/.config/quickshell/dotfiles/menu/Catalog.js). Para personalizar sem alterar o catálogo, crie `${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/menu.json` com uma lista de itens. Use um ID com pontos para escolher o submenu e passe o executável e cada argumento em elementos separados de `command`. Para esconder uma entrada, use o ID existente e `hidden: true`.

```json
[
  {
    "id": "learn.arch-wiki",
    "label": "ArchWiki",
    "keywords": "manual pacman",
    "command": ["xdg-open", "https://wiki.archlinux.org/"]
  },
  {"id": "settings.controls.world-clock", "hidden": true}
]
```

O texto e a hierarquia seguem a ideia do [menu de referência](https://github.com/omacom/omarchy/blob/v4.6.0/default/omarchy/omarchy-menu.jsonc). As ações chamam os utilitários dos módulos Stow e os painéis desta sessão.

### Configuração da barra e dos painéis

| Arquivo ou pasta | Ajuste |
|---|---|
| [`BarLayout.qml`](../quickshell/.config/quickshell/dotfiles/BarLayout.qml) | Ordem nos cinco grupos, altura, formato do relógio, cidades, OSD e notificações. Remova o nome de um widget da lista para ocultá-lo. |
| [`bar/`](../quickshell/.config/quickshell/dotfiles/bar) | Barra por monitor, workspaces, título de janela, bandeja, microfone, mídia, teclado e indicadores. |
| [`panels/`](../quickshell/.config/quickshell/dotfiles/panels) | Calendário, relógio mundial, áudio, mídia, rede, Bluetooth, monitores, agentes, energia, clima e OSD. Os painéis mantêm acesso aos editores completos para operações adicionais. |
| [`notifications/`](../quickshell/.config/quickshell/dotfiles/notifications) | Toasts na tela em foco, agrupados por aplicativo, ações da notificação e histórico pelo menu de controles. O sino pode ser adicionado ao layout via QML. |
| [`Notifications.qml`](../quickshell/.config/quickshell/dotfiles/Notifications.qml) | Servidor D-Bus e até 100 registros em `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-quickshell/notifications.json`. Itens transitórios ficam fora do histórico. Após reiniciar, os registros conservam o texto e a hora. |
| [`Theme.qml`](../quickshell/.config/quickshell/dotfiles/Theme.qml) | Lê a paleta ativa do módulo [`themes`](tema-e-mise.md), com Tokyo Night como padrão. |

A ordem segue a barra da sessão anterior. A previsão usa São Paulo inicialmente. Edite `weatherLocation` no layout para trocar as coordenadas consultadas no Open-Meteo. `Super+Shift+Space` oculta ou mostra a barra. As atualizações do Arch seguem pelo pacman. [API Open-Meteo](https://open-meteo.com/en/docs)

O widget `agents` usa leitores locais. O leitor padrão do Codex consulta o fim dos 12 arquivos de sessão modificados mais recentemente em `${CODEX_HOME:-$HOME/.codex}/sessions`. Ele mostra tokens da última sessão registrada e percentuais quando encontra uma janela ainda válida. Para incluir outros agentes, declare seus leitores no [arquivo de configuração de consumo](../codex-skills/.agents/skills/linux-desktop-config/references/quickshell.md#leitores-de-consumo-de-agentes). O painel exibe todos os agentes com dados e a barra usa o primeiro. Remova `agents` de `BarLayout.qml` para suspender a leitura periódica fora do painel. [Eventos de uso do Codex](https://github.com/openai/codex/discussions/56932) · [Contagem de tokens do Codex](https://github.com/openai/codex/blob/main/codex-rs/tui/src/token_usage.rs)

O dock inferior fica desativado. Agende lembretes no menu ou com `Super+Ctrl+R`. Os lembretes usam timers transitórios do systemd de usuário. `Super+Ctrl+E` abre o Rofimoji e copia o emoji escolhido. [Rofimoji](https://github.com/fdw/rofimoji) · [Timers do systemd-run](https://www.freedesktop.org/software/systemd/man/latest/systemd-run.html)

### Controles do desktop

- **Áudio.** Escolha a entrada e a saída, ajuste nível e mute e use o mixer de reprodução e captura por aplicativo. O microfone na barra muda o mute e abre o painel com clique direito.
- **Wi-Fi.** Veja adaptadores, procure redes, conecte a redes abertas ou pessoais com senha e abra o portal cativo quando houver. Redes ocultas e empresariais e ajustes avançados entram no editor do NetworkManager.
- **Bluetooth.** Procure dispositivos, confirme PIN/código no painel, conecte, desconecte e remova dispositivos. Blueman fica disponível para operações adicionais.
- **Modos rápidos.** Em **Ações**, **Manter acordado** inibe o descanso por inatividade. **Apresentação** também recolhe a barra e os banners enquanto ativo. Ao sair, a sessão retoma as preferências de barra e Não Perturbe que estavam em uso.

### Posição e brilho dos monitores

No painel **Monitores**, selecione uma tela no mapa e arraste ou use as setas. Escolha resolução e frequência do modo, escala e rotação. Mudanças passam por uma prévia com cronômetro e voltam ao estado anterior se você não confirmar a tempo. O estado confirmado fica em `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-monitors/`. O arquivo `standalone-local.lua` mantém a precedência. [Configuração de monitores do Hyprland](https://wiki.hypr.land/0.57.0/configuring/core/monitors/)

O brilho dos monitores externos é controlado via DDC/CI. Seus conectores DP-3 e HDMI-A-1 expõem barramentos DDC. Quando o kernel identifica um único barramento por conector, o painel tenta usá-lo automaticamente. Se precisar indicar um barramento manualmente, confirme com `ddcutil detect` e adicione uma linha como `DP-3 4` a `~/.config/dotfiles/brightness.conf`. Monitores internos compatíveis usam `brightnessctl`. As teclas XF86 de brilho operam na saída em foco. [ddcutil](https://www.ddcutil.com/getvcp/)

## Origem e escolhas para revisar

- **Hyprland.** As preferências pessoais vêm de [`input.lua`](../hypr/.config/hypr/input.lua), [`bindings.lua`](../hypr/.config/hypr/bindings.lua), [`monitors.lua`](../hypr/.config/hypr/monitors.lua) e [`steam.lua`](../hypr/.config/hypr/steam.lua). Os atalhos úteis, a sequência de animações e o tratamento de superfícies XWayland foram adaptados dos defaults Lua do Omarchy 4.5.0. Os modos do layout usam API nativa. Vale decidir se o modo flutuante por workspace, sua persistência e a renumeração ao trocar conectores fazem falta. [Defaults de origem](https://github.com/omacom/omarchy/tree/v4.5.0/default/hypr) · [Licença MIT](../codex-skills/.agents/skills/LICENSE.omarchy)
- **Barra.** A ordem inicial segue o `shell.json` do desktop anterior. O layout atual está em `BarLayout.qml`. O Fuzzel abre aplicativos quando o menu do Quickshell estiver indisponível.
- **Notificações.** Ações permanecem invocáveis enquanto o aplicativo mantém a notificação aberta. O histórico guarda texto simples, a política de silêncio deixa passar urgência crítica e toast agrupado apresenta o item mais recente do aplicativo e a quantidade pendente. Decidir a duração padrão, o tamanho do histórico, o comportamento de DND para urgentes e se quer abrir um agrupamento inteiro a partir do toast. A implementação usa o servidor oficial do Quickshell. [API de notificações](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Notifications/NotificationServer/)
- **Captura e inatividade.** A captura inteligente congela a tela enquanto você escolhe a área, janela ou monitor. A gravação usa o seletor do portal, e o bloqueio e a inatividade ficam com Hyprlock e Hypridle. [Captura e clipboard](captura-clipboard.md)

## Validação na nova sessão

Os dois perfis passaram no validador do Hyprland 0.57.2 com os módulos em um HOME temporário. O Quickshell oficial 0.3.2 carregou os painéis e seletores em modo offscreen. Os testes isolados cobriram a restauração da posição dos monitores, a solicitação de senha do Wi-Fi, o código de pareamento do Bluetooth, o recorte e o histórico do clipboard. A disposição das barras, o hardware e o portal precisam dos testes de sessão abaixo.

1. Rode `hyprctl configerrors` e `hyprctl monitors`. Teste ABNT2 e Caps, navegação por tecla e transferência de janelas/workspaces nas duas saídas. Valide em uma máquina com um só monitor usando o perfil genérico.
2. Bloqueie a sessão, espere o timer de inatividade e teste a suspensão. Use captura de região e de tela inteira, grave pelo portal, copie uma imagem de volta do Cliphist e compartilhe uma tela em um app Wayland.
3. Veja a barra em cada monitor, troque a saída e a entrada de áudio, abra um menu de bandeja e desative um widget em `BarLayout.qml`. Confira os logs com `journalctl --user -u dotfiles-quickshell.service -b`.
4. Rode `notify-send -a Teste 'Notificação' 'Corpo'` duas vezes e confira o agrupamento. Teste uma ação com `notify-send -a Teste -A abrir=Abrir 'Ação'`. Alterne Não Perturbe, confirme que chegam registros no histórico e reinicie o serviço para conferir a persistência.
5. Faça uma alteração de monitores e deixe a prévia expirar. Teste o brilho de cada saída e conecte uma rede Wi-Fi e um dispositivo Bluetooth pelos painéis.
