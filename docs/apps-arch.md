# Aplicativos e associações no Arch e CachyOS

O manifesto inicial traz os aplicativos de desktop escolhidos, Python e Node.js do Arch, e as ferramentas de trabalho usadas nos dotfiles. Use o inventário para recuperar outros aplicativos na medida em que precisar.

## Instalação confirmada

Na instalação nova, a partir da raiz do repositório, use a lista de pacotes. [Manifesto de aplicativos](../system/arch/packages/apps.txt)

```sh
xargs -a system/arch/packages/apps.txt sudo pacman -Syu --needed
```

- **GNOME Calculator.** O launcher encontra `org.gnome.Calculator.desktop` e a sessão Hyprland usa `gnome-calculator` no atalho de calculadora. [Arquivos do pacote](https://archlinux.org/packages/extra/x86_64/gnome-calculator/files/)
- **Chromium.** Fornece o navegador e o modo janela de aplicativo usado pelo utilitário de web apps. [Pacote Chromium](https://archlinux.org/packages/extra/x86_64/chromium/)
- **zoxide.** Com o módulo `zsh` aplicado, a configuração existente inicializa o zoxide quando o binário está no `PATH` e associa `cd` a `z`. Para conferir em um novo terminal Zsh, rode `command -v zoxide`, `alias cd` e `whence -w z`. [Configuração Zsh](../zsh/.zshrc#L105) · [Inicialização no Zsh](https://github.com/ajeetdsouza/zoxide#zsh)

Ao escolher o módulo `zsh` numa instalação limpa, instale também `zsh`, `fzf`, `atuin` e `openssh`. A configuração chama esses executáveis na inicialização e usa o Git da base para buscar o Zinit e seus plugins. [Configuração Zsh](../zsh/.zshrc)

## Inventário para recuperar programas

O [export de 6 de dezembro de 2026](../system/arch/packages/installed-2026-12-06.tsv) contém todos os 1.282 pacotes instalados neste computador. A coluna `reason` marca 262 como explícitos. Isso inclui apps escolhidos pelo usuário e pacotes provisionados pela distro. A coluna `configured_repos` lista os repositórios configurados que anunciavam o nome do pacote no momento da coleta, na ordem do pacman. Ela não informa de onde veio a versão instalada. `foreign` significa que o nome não aparecia em nenhum desses repositórios.

```sh
# Ver os pacotes explícitos para escolher os que valem instalar de novo.
awk -F '\t' 'NR==1 || $3=="explicit"' system/arch/packages/installed-2026-12-06.tsv

# Ver os que só apareciam no repositório do Omarchy ou fora dos repos configurados.
awk -F '\t' 'NR==1 || $4=="omarchy" || $4=="foreign"' system/arch/packages/installed-2026-12-06.tsv

# Exportar outra máquina ou atualizar a fotografia do inventário.
system/arch/packages/export-installed > "/tmp/pacotes-instalados-$(date +%F).tsv"
```

Com o Arch novo iniciado, `pacman -Si nome-do-pacote` confere a disponibilidade antes de instalar. FreeCAD e os aplicativos que você só usa em alguns projetos podem ficar no inventário até serem necessários. A resolução das dependências fica com o pacman.

## Web apps e padrões sob demanda

Aplique `desktop-apps` para colocar `dotfiles-apps` no seu `~/.local/bin`. O módulo usa Python 3. Depois, crie só os web apps que quiser. O comando salva a entrada do launcher no diretório XDG de aplicativos e usa o perfil normal do Chromium. O ID é escolhido por você. `--icon` aceita um nome do tema de ícones ou um caminho absoluto. Para remover, apague a entrada com o ID correspondente.

```sh
stow -n -v -t "$HOME" desktop-apps
stow -v -t "$HOME" desktop-apps
dotfiles-apps webapp whatsapp 'WhatsApp Web' 'https://web.whatsapp.com/'
```

Escolha o padrão de cada categoria depois de instalar o aplicativo. As opções são `browser`, `terminal`, `files`, `pdf`, `image`, `video`, `audio` e `text`. Cada categoria configura um conjunto de tipos comuns. Para mais tipos, repita `--mime tipo/subtipo`. Os padrões anteriores ficam disponíveis como fallback e os arquivos já gerenciados por Stow mantêm o link. [Especificação de associações](https://specifications.freedesktop.org/mime-apps/latest/default.html)

```sh
dotfiles-apps default browser chromium.desktop
dotfiles-apps default terminal com.mitchellh.ghostty.desktop
dotfiles-apps default files org.gnome.Nautilus.desktop
dotfiles-apps default pdf org.gnome.Evince.desktop
dotfiles-apps default image imv.desktop
dotfiles-apps default video mpv.desktop --mime video/avi
dotfiles-apps default audio mpv.desktop
dotfiles-apps default text nvim.desktop
```

Se reutilizar o HOME atual, confira se existe um `hyprland-mimeapps.list` com entradas do Omarchy. Esse arquivo tem precedência sobre o `mimeapps.list` genérico no Hyprland. Remova as entradas antigas quando deixar de usar o redirecionador da distro. [Precedência de arquivos MIME](https://specifications.freedesktop.org/mime-apps/latest/file.html)

## Padrões escolhidos para a instalação nova

| Função | Pacote atual | ID do aplicativo | Preferência consultada |
| --- | --- | --- | --- |
| Terminal | `ghostty` | `com.mitchellh.ghostty.desktop` | `xdg-terminals.list` |
| Navegador | `chromium` | `chromium.desktop` | `text/html`, `x-scheme-handler/http`, `x-scheme-handler/https` |
| Explorador gráfico | `nautilus` | `org.gnome.Nautilus.desktop` | `inode/directory` |
| PDF | `evince` | `org.gnome.Evince.desktop` | `application/pdf` |
| Imagens | `imv` | `imv.desktop` | `image/png`, `image/jpeg` |
| Vídeo e áudio | `mpv` | `mpv.desktop` | `video/mp4`, `video/x-matroska`, `audio/mpeg`, `audio/flac` |
| Editor de texto | `neovim` | `nvim.desktop` | `text/plain` |

No Omarchy 4.5.0-3, `xdg-settings` e as associações `http` e `https` apontam para `omarchy-browser.desktop`. O resolvedor `omarchy-cmd-default-browser` retorna `chromium.desktop`, que também abre HTML local. Na instalação nova, a escolha do navegador vai apontar diretamente para a Desktop Entry do aplicativo. [Resolvedor do Omarchy](https://github.com/omacom/omarchy/blob/v4.5.0/bin/omarchy-cmd-default-browser)

Na sessão independente, o terminal abre pelo `xdg-terminal-exec`, do pacote de mesmo nome. A ordem de preferência fica em `${XDG_CONFIG_HOME:-$HOME/.config}/xdg-terminals.list`, com um ID por linha. Se a sessão precisar de um terminal antes da rodada de escolhas, instale um emulador da tabela ou das opções abaixo. Para o navegador e os arquivos, a sessão usa `xdg-settings` e `xdg-open`, ambos do pacote `xdg-utils`. Os padrões de arquivos e URLs usam o grupo `[Default Applications]` de `mimeapps.list`. [Terminal padrão](https://github.com/Vladimir-csp/xdg-terminal-exec/blob/master/xdg-terminal-exec.1.scd) · [Manual do xdg-settings](https://man.archlinux.org/man/xdg-settings.1) · [Associações MIME](https://specifications.freedesktop.org/mime-apps/latest/default.html)

Para conferir as escolhas depois de aplicá-las, rode os comandos na própria sessão gráfica.

```sh
XTE_CACHE_ENABLED=0 xdg-terminal-exec --print-id
xdg-settings get default-web-browser
for mime in x-scheme-handler/http x-scheme-handler/https text/html \
    inode/directory application/pdf image/png video/mp4 audio/mpeg text/plain; do
    printf '%s\t' "$mime"
    xdg-mime query default "$mime"
done
```

## Aplicativos instalados sob demanda

- **Yazi.** Instale `yazi` se for usar o explorador no terminal. O módulo existente declara a dependência do plugin `ouch` em `package.toml`. Para aplicar o módulo, simule com `stow -n -v -t "$HOME" yazi` e só então rode `stow -v -t "$HOME" yazi`. A associação `inode/directory` fica para o explorador gráfico escolhido. [Módulo `yazi`](../yazi) · [Pacote Yazi](https://archlinux.org/packages/extra/x86_64/yazi/)
- **KiCad.** Instale `kicad` quando precisar. `kicad-library` e `kicad-library-3d` fornecem as bibliotecas conforme a necessidade dos projetos. [Pacote KiCad](https://archlinux.org/packages/extra/x86_64/kicad/)
- **Steam.** Habilite `[multilib]` na instalação Arch e instale `system/arch/packages/gaming-amd.txt` com o mesmo fluxo normal de atualização. O manifesto inclui Steam e os provedores AMD de OpenGL e Vulkan de 32 bits. [Manifesto de jogos](../system/arch/packages/gaming-amd.txt) · [Pacote Steam](https://archlinux.org/packages/multilib/x86_64/steam/)
