# Temas do desktop e runtimes por projeto

O módulo [`themes`](../themes) permite trocar a paleta na sessão independente. O `pacman` fornece Go e Java. Cada projeto pode usar o mise para versões específicas.

## Troca de tema

Na raiz do repositório, simule e aplique o módulo. Ele precisa de Python 3.11 ou superior. Na sessão independente, abra **Aparência → Temas** no menu de ações, use `Super+Ctrl+T` ou chame o utilitário.

```sh
stow -n -v -t "$HOME" themes
stow -v -t "$HOME" themes
systemctl --user daemon-reload

~/.local/bin/dotfiles-theme list
~/.local/bin/dotfiles-theme set tokyo-night
~/.local/bin/dotfiles-theme current
~/.local/bin/dotfiles-theme show tokyo-night
```

O catálogo padrão contém apenas o Tokyo Night original, com os valores adaptados do tema de Enkia para os componentes deste desktop. Imagens e iconografia ficam a seu critério. [Tema original](https://github.com/tokyo-night/tokyo-night-vscode-theme) · [Licença MIT](../themes/.config/dotfiles/themes/LICENSE.tokyo-night)

A troca gera os arquivos de tema em `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/theme` e atualiza o link `${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles-theme-active`. As paletas do Stow e as preferências da sessão ficam nos arquivos editáveis de origem.

| Componente | Efeito |
|---|---|
| Quickshell | Atualiza os menus, a barra, os controles e as notificações. |
| Hyprland | Recarrega os contornos e a cor de fundo. O arquivo `standalone-local.lua` é carregado por último e continua podendo sobrescrever as cores. |
| Hyprlock | Lê as cores no próximo bloqueio e preserva o layout em `hyprlock-layout.conf`. |
| Ghostty | Lê as cores no próximo lançamento e recarrega a instância iniciada pelo serviço systemd oficial. Em outras instâncias, pressione `Ctrl+Shift+,` para reler a configuração. |
| GTK e Qt | Fragmentos opcionais para GTK 3, GTK 4/libadwaita e Qt6CT. A aparência de cada aplicativo depende do suporte do toolkit. |
| Login gráfico | Usa a própria configuração do [greeter](login-arch.md), acessível à conta de sistema que rende a tela antes da sessão. |

Os módulos `ghostty` e `ghostty-work` já incluem o fragmento como opcional. A configuração do Ghostty na máquina atual é um arquivo próprio. Mantenha seu arquivo e acrescente esta linha se quiser habilitar as cores:

```ini
config-file = ?../dotfiles-theme-active/ghostty.conf
```

A inclusão preserva as outras opções do terminal. Para cores manuais com mais prioridade, carregue seu fragmento de cores depois do fragmento do tema. [Configuração do Ghostty](https://ghostty.org/docs/config#splitting-into-multiple-files) · [Recarregamento pelo systemd](https://ghostty.org/docs/linux/systemd#reloading-the-config)

O módulo inclui o cursor Adwaita de 24 px. A barra usa JetBrainsMono Nerd Font. Se quiser fazer sua própria variante depois, coloque o TOML em `${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/themes-local`. Esse diretório tem precedência sobre o catálogo. [Fonte](https://archlinux.org/packages/extra/any/ttf-jetbrains-mono-nerd/) · [Cursor](https://archlinux.org/packages/extra/any/adwaita-cursors/)

### GTK 3, GTK 4 e Qt 6

Depois de aplicar Tokyo Night, habilite só os toolkits que quiser na instalação nova. Para Qt, instale `qt6ct` e entre de novo na sessão UWSM para que os aplicativos recebam o ambiente.

```sh
dotfiles-theme toolkit gtk
dotfiles-theme toolkit qt
```

O utilitário escreve apenas arquivos ausentes. Se já houver um `gtk.css`, adicione a importação abaixo no começo dele, trocando `gtk4.css` por `gtk3.css` no arquivo da versão 3.

```css
@import url("../dotfiles-theme-active/gtk4.css");
```

Se já houver `qt6ct.conf`, selecione o estilo Fusion e ative a paleta personalizada em `[Appearance]`. Aponte `color_scheme_path` para o caminho absoluto de `~/.config/dotfiles-theme-active/qt6ct-colors.conf`, ou o equivalente no seu `XDG_CONFIG_HOME`. As preferências de tema do próprio aplicativo podem ter precedência. [GTK CSS](https://docs.gtk.org/gtk4/css-properties.html) · [Libadwaita](https://gnome.pages.gitlab.gnome.org/libadwaita/doc/main/css-variables.html) · [Qt6CT no Arch](https://archlinux.org/packages/extra/x86_64/qt6ct/)

## Papel de parede

Cada tema pode lembrar sua própria imagem. O serviço de usuário usa `swaybg`. Para WebP, instale também `webp-pixbuf-loader`. A opção `--pick` abre o seletor `zenity`. Sem imagem, aparece a cor de fundo da paleta. [swaybg](https://archlinux.org/packages/extra/x86_64/swaybg/) · [Decodificador WebP](https://archlinux.org/packages/extra/x86_64/webp-pixbuf-loader/)

```sh
dotfiles-theme wallpaper ~/Pictures/fundo.webp
dotfiles-theme wallpaper --pick
dotfiles-theme wallpaper --clear
```

O wallpaper antigo continua no seu disco local e está excluído do Git. Guarde a imagem em seu backup pessoal e escolha o arquivo com o seletor depois da reinstalação. O tema funciona também com um fundo sólido.

## Go e Java

Instale os pacotes `go` e `jdk-openjdk` conforme precisar em cada máquina. No Zsh, os executáveis vêm do sistema, inclusive dentro do diretório de um projeto, até uma chamada explícita a `mise exec`. [Go no Arch](https://archlinux.org/packages/extra/x86_64/go/) · [JDK no Arch](https://archlinux.org/packages/extra/x86_64/jdk-openjdk/)

Para fixar versões num projeto, instale também `mise` e use um `mise.toml` na raiz do projeto. O [exemplo](examples/mise.toml.example) mostra versões exatas para Go e Java. Declare no arquivo só os runtimes que o projeto precisa fixar. Os demais continuam disponíveis pelo `PATH` do sistema. [Pacote do mise](https://archlinux.org/packages/extra/x86_64/mise/) · [Configuração por projeto](https://mise.jdx.dev/configuration.html) · [Referência de `mise exec`](https://mise.jdx.dev/cli/exec.html)

```sh
# Em um projeto com mise.toml
mise install
mise exec -- go version
mise exec -- java -version
```

Ao reutilizar o HOME do Omarchy, rode `mise config ls`. Se o arquivo de usuário `~/.config/mise/config.toml` ainda declarar `go = "latest"` e `java = "latest"` em `[tools]`, retire essas duas entradas e preserve as demais preferências. As versões já instaladas ficam em `~/.local/share/mise` e podem ser usadas pelos projetos. Arquivos em `/etc/mise` pertencem à instalação do sistema de origem. Se sua configuração pessoal ativar `mise activate` ou adicionar `mise/shims` ao `PATH`, retire essa inicialização ao adotar o fluxo explícito. O módulo Zsh deste repositório já segue esse fluxo. [Ordem dos arquivos de configuração do mise](https://mise.jdx.dev/configuration.html)

### Conferência

Rode o primeiro bloco fora e dentro do projeto. O caminho esperado é `/usr/bin/go` e `/usr/bin/java` com os pacotes do Arch instalados. Dentro de um projeto que fixa os dois runtimes, o segundo bloco mostra os caminhos do mise. Confira as versões e repita o primeiro bloco para verificar o ambiente do Zsh após a execução.

```sh
command -v go java
go version
java -version
```

```sh
mise exec -- sh -c 'command -v go java; go version; java -version'
```

## Runtimes na instalação inicial

Python, Node.js e npm vêm do Arch no [manifesto de aplicativos](../system/arch/packages/apps.txt). Use as versões do pacman. Reserve o mise para um projeto que venha a precisar de versão específica.
