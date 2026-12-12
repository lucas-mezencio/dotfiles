# Dotfiles para uma instalação limpa de Arch

O alvo é Arch puro com um kernel `linux`, Limine e Btrfs sobre LUKS. O roteiro parte de uma instalação limpa e permite escolher os módulos Stow por máquina. A comparação com CachyOS fica para uma rodada posterior.

## Por onde começar

1. Prepare o Arch com os [pacotes da base e do hardware](base-arch-cachyos.md). Mantenha o Limine e configure a entrada manual do Windows na ESP do Kingston. O guia cobre hibernação dentro do LUKS, retenção de snapshots e a integração opcional com o Limine.
2. Com a base iniciada, aplique [Hyprland e Quickshell](desktop-hyprland.md) e entre pelo TTY com `dotfiles-hyprland desktop`. Esse é o perfil das duas telas deste PC. Confira atalhos, áudio, captura, bloqueio e portais na sessão. O [login gráfico](login-arch.md) entra depois que a sessão funcionar pelo TTY.
3. Aplique os módulos `themes`, `desktop-apps` e `codex-skills` com Stow. Use o [menu da sessão](desktop-hyprland.md#menu-do-desktop), aplique [Tokyo Night](tema-e-mise.md) e configure os padrões e web apps que quiser. Use o [inventário de pacotes instalados](apps-arch.md#inventário-para-recuperar-programas) para buscar o que precisar.

O [checklist do Omarchy 4.5](checklist-omarchy.md) continua como inventário histórico. Para comparar uma função, parta do comportamento que usa no desktop, confira a configuração efetiva da versão instalada e procure a implementação correspondente nos guias. O Omarchy atual é 4.6 e migrou o greeter de SDDM para greetd com Quickshell.

## Guias de instalação

1. [Base, hardware, Limine e LUKS2](base-arch-cachyos.md)
2. [Sessão independente de Hyprland e Quickshell](desktop-hyprland.md)
3. [Skills portáveis para o Codex](skills-codex.md)
4. [Tema Tokyo Night e mise por projeto](tema-e-mise.md)
5. [Aplicativos e associações](apps-arch.md)
6. [Login gráfico com greetd e Quickshell](login-arch.md)

As decisões e os testes que precisam do desktop físico estão no [registro de revisão](revisao-migracao.md).

## 1. Base do sistema, Limine e hardware

**O Omarchy faz detecção parcial.** `install/hardware/vulkan.sh` escolhe o Vulkan pela GPU detectada e `nvidia.sh` tem uma rotina própria para NVIDIA. A lista geral também inclui o metapacote `linux-firmware`. No desktop inventariado, `nvidia-utils` e `lib32-nvidia-utils` estavam instalados, embora a única GPU detectada fosse Radeon. A lista abaixo parte do hardware presente. [Instalação de hardware do Omarchy 4.5.0](https://github.com/omacom/omarchy/tree/v4.5.0/install/hardware)

| Hardware ou função | Pacotes para Arch puro |
|---|---|
| Base e boot UEFI | `base`, `linux`, `mkinitcpio`, `limine`, `efibootmgr`, `dosfstools`, `cryptsetup`, `btrfs-progs`, `git`, `stow` |
| Ryzen 7 5700X3D | `amd-ucode` |
| Radeon Navi 23, família RX 6600, driver `amdgpu` | `linux-firmware-amdgpu`, `mesa`, `vulkan-radeon` |
| Wi-Fi MediaTek MT7922 e Bluetooth associado | `linux-firmware-mediatek`, `networkmanager`, `wireless-regdb`, `bluez`, `bluez-utils` |
| Ethernet Realtek RTL8111/8168, driver `r8169` | `linux-firmware-realtek` e o mesmo `NetworkManager` do Wi-Fi |
| Áudio da placa-mãe e HDMI/DP, driver `snd_hda_intel` | `pipewire`, `pipewire-audio`, `pipewire-alsa`, `pipewire-pulse`, `wireplumber`, `alsa-utils` |
| Steam e jogos de 32 bits, se escolhidos na etapa 5 | `lib32-mesa` e `lib32-vulkan-radeon` via `multilib` |

Os drivers dos dispositivos detectados vêm no kernel. Habilite `NetworkManager.service` e `bluetooth.service`. [Firmware AMDGPU](https://archlinux.org/packages/core/any/linux-firmware-amdgpu/) · [Firmware MediaTek](https://archlinux.org/packages/core/any/linux-firmware-mediatek/) · [Firmware Realtek](https://archlinux.org/packages/core/any/linux-firmware-realtek/)

- **Limine.** O modelo usa Tokyo Night e entradas para `linux` e seu initramfs de recuperação. O guia cobre a atualização do binário na ESP e a entrada manual do Windows. [Initramfs e Limine](base-arch-cachyos.md#initramfs-e-menu-do-limine)
- **Criptografia.** Manter a estrutura atual como referência, com ESP FAT32 em `/boot` e raiz Btrfs sobre LUKS2, desbloqueada por senha. Para Arch limpo, usar `mkinitcpio` com `systemd` e `sd-encrypt`, UUID LUKS da nova instalação e subvolume `@`. O Ryzen tem aceleração AES. Na instalação atual, o uso da raiz criptografada não teve impacto perceptível no dia a dia. O custo de I/O nesta máquina segue sem medição. [Parâmetros de desbloqueio do systemd](https://www.freedesktop.org/software/systemd/man/latest/systemd-cryptsetup-generator.html)
- **Hibernação e snapshots.** A retomada usa o swapfile dentro do LUKS. A retenção inicial é de um snapshot numerado para a raiz e um para a home. A entrada para iniciar por snapshots da raiz é opcional. [Hibernação](base-arch-cachyos.md#hibernação-e-zram) · [Snapshots](base-arch-cachyos.md#snapshots-do-sistema-e-da-home)
- **Aceite.** Desbloquear e iniciar pelo Limine, testar a entrada de recuperação e repetir o boot após uma atualização normal. Já no desktop físico, validar Ethernet, Wi-Fi, Bluetooth, áudio analógico e HDMI/DP, além de confirmar que OpenGL e Vulkan usam a Radeon.

## 2. Hyprland primeiro, Quickshell depois

O módulo `hypr` inclui as preferências pessoais e o ponto de entrada da sessão independente, em Lua nativo. [Guia da sessão](desktop-hyprland.md)

- Preservar ABNT2, Caps remapeado, sensibilidade do mouse, `DP-3` a 180 Hz, `HDMI-A-1` a 60 Hz, escala 1 e espaçamento de 2 px. Colocar as saídas em um perfil deste desktop, com modo preferido e posição automática como padrão para outras máquinas.
- Preservar `Super+HJKL`, vírgula e ponto para workspaces, as combinações entre monitores, `Super+C` para fechar, scratchpad, troca de layout e as regras de Steam que mantêm os toasts pequenos e sem foco. Trazer as regras de janela, animações e atalhos úteis como Lua local. Deixar de fora provisioning, atalhos promocionais e regras específicas de hardware ausente. [Configuração Lua do Hyprland](https://github.com/hyprwm/Hyprland/blob/main/example/hyprland.lua)
- Usar `hyprland`, `uwsm`, `xorg-xwayland`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk` e `hyprpolkitagent`. Para lock e idle, `hyprlock` e `hypridle`, com bloqueio após cinco minutos. Para captura e clipboard, `grim`, `slurp`, `wl-clipboard` e `cliphist`. A gravação usa `gpu-screen-recorder`, a luz noturna usa `hyprsunset` e o `fuzzel` fica como launcher de reserva. [UWSM](https://github.com/Vladimir-csp/uwsm) · [Portal do Hyprland](https://github.com/hyprwm/xdg-desktop-portal-hyprland)

O módulo Stow `quickshell` inicia uma instância por sessão via systemd de usuário. A configuração da barra e a ordem dos widgets ficam em `BarLayout.qml`. A referência de compatibilidade é o pacote `quickshell` do Arch. [Pacote oficial](https://archlinux.org/packages/extra/x86_64/quickshell/) · [APIs do Quickshell](https://quickshell.org/docs/v0.3.2/)

| Módulo | Comportamento a trazer |
|---|---|
| Barra e navegação | Barra superior por monitor, workspaces, janela ativa, bandeja, layout de teclado, launcher e menu do sistema |
| Painéis e widgets | Relógio e calendário, áudio e microfone, mídia, rede, Bluetooth, monitores, energia e indicadores de gravação, luz noturna e DND |
| Notificações | Um servidor D-Bus, toasts agrupados, ações, dispensar, histórico persistente e Não Perturbe. Abrir o histórico pela barra para preservar os atalhos de workspace |
| Controles rápidos | OSD de volume e brilho, histórico do clipboard e integração com captura. Para brilho, os conectores expõem canais DDC e a máquina não tem backlight interno. Usar `ddcutil` só nas saídas em que o controle for confirmado |
| Outros controles | Clima, relógio mundial, lembretes e seletor de emojis por atalho. Indicador de bateria disponível para máquinas que tiverem bateria |

**Aceite.** Primeiro validar o Hyprland sozinho, incluindo atalhos, dois monitores, lock, suspensão, captura e compartilhamento de tela. Depois validar a barra nas duas telas, troca de áudio, bandeja e notificações com ações, histórico e DND. Confirmar que desligar um widget preserva os demais e que a sessão funciona com os pacotes oficiais e sem acesso a `/usr/share/omarchy`.

## 3. Skills sem dependência do Omarchy

- Adaptar as três skills locais, que hoje são symlinks para `/usr/share/omarchy`. A de **desktop Linux** cobre investigação e ajustes de Hyprland, Quickshell, systemd e portais. A de **diagnóstico de crashes** preserva `coredumpctl`, journal e simbolização. A de **apps Qt Quick** preserva o fluxo C++/QML e o empacotamento Arch quando aplicável.
- Colocar as três em um módulo Stow opcional para o Codex. Trocar comandos e caminhos específicos da distro pelos equivalentes do sistema, remover o fluxo de reporte ao Omarchy e preservar atribuição e licença nos trechos reaproveitados. Validar a estrutura das skills e testar cada uma com uma tarefa representativa. [Skills de origem](https://github.com/omacom/omarchy/tree/v4.5.0/default/agents/skills) · [Licença](https://github.com/omacom/omarchy/blob/v4.5.0/LICENSE)

## 4. Temas e mise

- Começar pelo **Tokyo Night**, que é o tema ativo. Extrair paleta, fontes, cursor e wallpaper para um módulo próprio, com a origem de cada asset. Hyprland e Quickshell já terão valores locais suficientes para iniciar na etapa 2. A troca de tema passa a ser uma escolha explícita do usuário.
- O mise atual gerencia **Go e Java** globalmente. Deixar o `pacman` fornecer as versões do sistema e oferecer `mise` como opção para projetos que precisem fixar versões. O padrão será `mise.toml` por projeto e `mise exec` para entrar naquele ambiente. Sem ativação global nem shims no `PATH` padrão do Zsh. Validar `command -v` e as versões dentro e fora de um projeto. [Documentação do `mise exec`](https://mise.jdx.dev/cli/exec.html)

## 5. Programas e padrões sob demanda

- **Confirmados.** Ghostty, Chromium, Nautilus, GNOME Papers, imv, mpv e ferramentas de trabalho e runtime no manifesto. Steam fica no perfil AMD para jogos. Yazi, KiCad, FreeCAD e outros aplicativos podem ser instalados quando forem necessários.
- **Preferências.** O módulo Stow `desktop-apps` instala o utilitário `dotfiles-apps` para criar web apps e registrar associações XDG por categoria. A [lista exportada do pacman](../system/arch/packages/installed-2026-12-06.tsv) fica disponível para recuperar os demais programas.

Rode `stow -n -v -t "$HOME" nome-do-modulo` antes de aplicar cada módulo em um usuário novo.
