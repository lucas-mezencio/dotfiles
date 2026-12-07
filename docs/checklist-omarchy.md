# O que trazer do Omarchy

Marque com `[x]` os comportamentos que quer na instalação nova. Dá para escolher um widget sem escolher seu painel completo, ou usar snapshots sem colocá-los no menu de boot. Quando houver alternativas, marque a que prefere e anote valores diferentes ao lado. Todas as caixas começam vazias, inclusive as que descrevem algo já implementado.

Inventário do desktop em 2 de dezembro de 2026, com `omarchy` e `omarchy-settings` 4.5.0-3. Onde há configuração local, ela é a referência. **Já tem** indica que existe código ou exemplo nos dotfiles. **Parcial** indica uma reprodução simplificada. **Em aberto** indica algo a escolher ou implementar. Os exemplos anteriores de base e desktop estão no [roteiro de migração](migracao-arch-cachyos.md).

## Os dois serviços que entraram nos dotfiles

São unidades do **systemd de usuário**, ligadas à sessão gráfica. Os arquivos só ficam disponíveis para o systemd depois de aplicar seus módulos. A unidade da barra é chamada pela sessão independente. A de gravação é chamada sob demanda pelo atalho.

| Unidade | Quem inicia e o que acontece | De onde veio a decisão |
|---|---|---|
| [`dotfiles-quickshell.service`](../quickshell/.config/systemd/user/dotfiles-quickshell.service) | O [script de início do desktop](../hypr/.local/bin/dotfiles-desktop-start) pede ao systemd de usuário que inicie o Quickshell com a configuração deste repositório. O processo hospeda barra, painéis e notificações. O systemd relança em falha, encerra com a sessão e cria o diretório privado de histórico em `~/.local/state/dotfiles-quickshell` no ambiente padrão. | Adicionei a unidade para supervisionar o shell. No Omarchy, o autostart Lua chama `omarchy-launch-shell`, um script que supervisiona o processo e envia logs ao journal com `systemd-cat`. |
| [`dotfiles-recording.service`](../hypr/.config/systemd/user/dotfiles-recording.service) | `Super+Alt+Print` chama [`dotfiles-desktop record`](../hypr/.local/bin/dotfiles-desktop). Ele inicia a unidade quando está parada, abre o seletor do portal e grava com GPU Screen Recorder. Ao pressionar de novo, o systemd manda `SIGINT` para finalizar o MP4, com até 20 s para parar. A barra consulta se a unidade está ativa. | Adicionei a unidade para controlar o PID e o encerramento da gravação. O Omarchy usa `omarchy-capture-screenrecording` e um auxiliar de processo. |

- [ ] Manter Quickshell como serviço de usuário, com reinício em falha e logs no journal.
- [ ] Iniciar Quickshell pelo autostart do Hyprland, com um comando explícito para reiniciar.
- [ ] Manter o serviço de usuário para gravação, com o mesmo atalho para iniciar e finalizar.
- [ ] Usar um gravador independente com interface gráfica ou controlar o processo com um script simples.

O serviço de sistema `limine-snapper-sync.service`, descrito abaixo, é uma terceira unidade de origem diferente. Ela já vem do pacote `limine-snapper-sync` instalado no Omarchy.

## Onde o Omarchy instala e configura as coisas

| Local | O que encontrei |
|---|---|
| `/usr/bin/omarchy-*` e `/usr/share/omarchy/bin/` | CLI e auxiliares para sessão, captura, rede, hardware, tema, apps, atualização, instalação e manutenção. Também há executáveis próprios fora desse prefixo, como `omasnap` e `omacut`. |
| `/usr/share/omarchy/{shell,config,default,themes,install,migrations}` | Shell QML e manifests, modelos de configuração, temas, provisionamento e migrações. A árvore de instalação inclui detecção de hardware, pós-instalação, configuração do usuário e login. |
| `/etc/skel`, `/etc/profile.d`, `/etc/xdg` e `~/.config` | Arquivos de primeiro login, bootstrap de shell, autostart XDG, defaults XDG, preferências e extensões do usuário. O estado gerado do tema fica em `~/.local/state/omarchy/current`. |
| `/etc/default/limine`, `/etc/limine-entry-tool.d`, `/etc/boot/hooks`, `/etc/mkinitcpio.conf.d`, `/etc/snapper`, `/boot` | Configuração declarativa e resultado gerado de boot, criptografia, Plymouth e recuperação. Parte vem de `omarchy-settings` e parte dos pacotes de integração Limine/Snapper. |
| `/etc/sddm.conf.d`, `/etc/pam.d`, `/usr/share/sddm`, `/usr/{local/,}share/wayland-sessions` | Tela de login, autenticação e arquivos que escolhem a sessão. Há configurações geradas pelo instalador e também defaults dos pacotes. |
| `/etc/systemd`, `/usr/lib/systemd`, `/etc/xdg/autostart`, `~/.config/systemd/user` | Serviços de sistema e usuário, timers, sockets, overrides, inibidores de suspensão e autostarts. Nem todo serviço fornecido está habilitado. |
| `/usr/share/libalpm/hooks`, `/etc/pacman.d/hooks`, `/etc/pacman.conf` | Gatilhos de atualização de boot, coordenação com snapshots, guardas e repositórios. |
| `/etc/{NetworkManager,sysctl.d,udev,modprobe.d,tmpfiles.d,sudoers.d,mise,fonts}` | Políticas de rede, memória, disco e USB, regras privilegiadas, runtimes e aparência. A presença de um arquivo indica configuração entregue, não que o hardware correspondente exista. |

A divisão dos pacotes e as etapas do instalador podem ser conferidas no [layout do Omarchy 4.5.0](https://github.com/omacom/omarchy/blob/v4.5.0/docs/file-layout.md) e no [instalador oficial](https://github.com/omacom/omarchy-iso).

## Disco, Btrfs, Snapper e backup

O Lexar NVMe usa uma ESP FAT32 de 2 GiB em `/boot` e raiz em LUKS2. Os mounts Btrfs atuais separam `@`, `@home`, `@pkg`, `@log` e `@steam_common`, este último na biblioteca Steam. O Kingston SATA tem a ESP do Windows e partições NTFS. A primeira entrega cobre o layout básico em exemplos. [Guia da base](base-arch-cachyos.md)

### Layout e criptografia

- [ ] Manter Btrfs com `@` em `/` para separar a recuperação da raiz dos dados pessoais.
- [ ] Manter `@home` em `/home`; decidir separadamente se ele terá snapshots.
- [ ] Manter `@pkg` para o cache do pacman, fora do snapshot da raiz.
- [ ] Manter `@log` para preservar logs quando restaurar a raiz.
- [ ] Manter `@steam_common` para os jogos da Steam, fora dos snapshots de raiz e de home.
- [ ] Usar compressão `zstd:3` onde hoje está configurada. A montagem de `@steam_common` não declara compressão própria.
- [ ] Manter o Windows no disco separado e tratar sua ESP como destino independente.
- [ ] Manter LUKS2 com senha e teclado ABNT2 no initramfs.
- [ ] Usar o fluxo `mkinitcpio` com `systemd` e `sd-encrypt` do exemplo já criado.
- [ ] Preservar o fluxo de desbloqueio do Omarchy com `cryptdevice=`, hook `encrypt` e Plymouth.
- [ ] Ter uma senha de recuperação adicional e um backup separado do cabeçalho LUKS.
- [ ] Avaliar desbloqueio do **disco** por FIDO2 ou TPM2, com senha de recuperação. É uma escolha separada da autenticação da tela bloqueada.

### Frequência, escopo e retenção dos snapshots

Neste host, `/etc/conf.d/snapper` lista só `root` e `/etc/snapper/configs/root` aponta para `/`. `omarchy update` pede um snapshot numerado **antes** do upgrade e o helper roda a limpeza. Configuração local igual ao template: `NUMBER_CLEANUP=yes`, `NUMBER_MIN_AGE=0`, `NUMBER_LIMIT=5`, `NUMBER_LIMIT_IMPORTANT=5`, `TIMELINE_CREATE=no`. O timer de timeline não tem link de habilitação. O de limpeza está habilitado e roda 10 min após o boot e, depois, a cada hora após a última ativação. O menu contém cinco grupos de snapshots. A listagem direta no Snapper ficou bloqueada pela permissão do ambiente, portanto cinco é a retenção configurada e a contagem visível no boot. [Template do Omarchy](https://github.com/omacom/omarchy/blob/v4.5.0/default/snapper/root) · [Configuração do Snapper](https://man.archlinux.org/man/snapper-configs.5)

- [ ] Snapshot manual sob demanda, com descrição.
- [ ] Um snapshot da raiz antes de atualizar, como no `omarchy update`, usando o fluxo do pacman que for escolhido.
- [ ] Par de snapshots antes/depois de transações de pacotes, com hook de integração para pacman. É alternativa ao snapshot único, que o Omarchy aciona pelo comando de atualização.
- [ ] Criar snapshots em horários fixos, além ou no lugar dos snapshots de atualização. Frequência desejada: ______.
- [ ] Usar Snapper apenas para `@` em `/`, como hoje.
- [ ] Criar política independente para `@home`, com frequência e retenção próprias: ______.
- [ ] Criar política para um subvolume específico de projetos ou dados: ______.
- [ ] Preservar cache `@pkg`, logs `@log` e jogos `@steam_common` fora das políticas de snapshot.
- [ ] Preservar o limite por número de cinco para a raiz, inclusive o valor configurado para snapshots marcados importantes.
- [ ] Definir outros limites da raiz: comuns ______, importantes ______, idade mínima ______.
- [ ] Se houver timeline, definir retenção por hora/dia/semana/mês: ______.
- [ ] Automatizar limpeza periódica com `snapper-cleanup.timer`.
- [ ] Definir limite de espaço no Btrfs ou reserva mínima, além da quantidade.
- [ ] Ter uma interface para listar, comparar, excluir e restaurar snapshots, além do CLI `snapper`.
- [ ] Ter backup em outro disco ou destino, por exemplo Btrfs send/receive, Borg ou restic. Snapshot local e backup externo resolvem falhas diferentes.
- [ ] Agendar Btrfs scrub para verificar os dados e registrar erros.
- [ ] Agendar TRIM para os SSDs conforme o suporte da instalação.

### Uso de snapshots no boot

`limine-snapper-sync.service` inicia o watcher como serviço de sistema. Ele sincroniza o menu com o Snapper e os arquivos de boot correspondentes. O drop-in da limpeza também chama a sincronização. O hook do pacman espera a sincronização terminar, e o pacote fornece listagem, remoção e restauração. A política local define cinco entradas em `/etc/default/limine`. O drop-in do pacote Omarchy propõe seis para acomodar a janela entre criar e limpar. O menu observado tem cinco datas, cada uma com `linux-omarchy` e `linux`. A integração usa `RESTORE_METHOD=replace` e um limite de 85% de ocupação para a ESP. [Limine Snapper Sync](https://gitlab.com/Zesko/limine-snapper-sync)

- [ ] Listar snapshots no Limine e manter kernel/initramfs ou UKI compatível com cada snapshot.
- [ ] Sincronizar o menu automaticamente ao criar, remover ou limpar snapshots.
- [ ] Separar retenção do Snapper e quantidade exibida no menu. Entradas de boot desejadas: ______.
- [ ] Exibir data, descrição e kernels por snapshot. Formato desejado: ______.
- [ ] Guardar só o kernel principal por snapshot para reduzir o espaço da ESP.
- [ ] Controlar ocupação da ESP e avisar se faltarem arquivos de boot ou espaço.
- [ ] Excluir entradas Windows e de recuperação dos conjuntos de snapshots.
- [ ] Iniciar snapshot somente leitura com camada de escrita temporária para recuperar o sistema.
- [ ] Oferecer restauração explícita após iniciar um snapshot, com aviso na sessão gráfica.
- [ ] Manter ferramenta de rollback manual sem catálogo de snapshots no menu.

## Boot, kernel e energia

O Omarchy gera o menu com `limine-entry-tool` fornecido por `limine-mkinitcpio-hook`. O menu ativo tem paleta Tokyo Night, timeout de 1 s, modo silencioso e `default_entry: 2`. Mostra `linux-omarchy`, `linux`, snapshots, fallback EFI e a entrada do Windows. O exemplo dos dotfiles tem menu estático, kernel Arch, initramfs normal e de recuperação, 5 s para seleção e instruções de atualização EFI. [Exemplo atual dos dotfiles](../system/arch/limine.conf) · [Configuração do Limine](https://github.com/Limine-Bootloader/Limine/blob/v12.x/CONFIG.md)

- [ ] Usar Arch puro como base da instalação e documentar os complementos.
- [ ] Usar CachyOS como base e aproveitar sua detecção de hardware e integração de boot.
- [ ] Manter Limine com entradas declaradas manualmente como no exemplo inicial.
- [ ] Gerar e ordenar entradas automaticamente via ferramenta de integração com pacman/mkinitcpio.
- [ ] Manter UKI na ESP, reunindo kernel, initramfs e comando de boot em um EFI.
- [ ] Manter kernel e initramfs como arquivos separados, com as entradas do Limine referenciando cada um.
- [ ] Usar `linux` do Arch como kernel principal.
- [ ] Usar o kernel do CachyOS quando a instalação for CachyOS.
- [ ] Instalar um segundo kernel, por exemplo `linux-lts`, como alternativa independente.
- [ ] Gerar initramfs de recuperação sem `autodetect` para o mesmo kernel. É diferente de um segundo kernel.
- [ ] Registrar EFI de fallback da placa-mãe, além da entrada UEFI normal.
- [ ] Atualizar a cópia do binário EFI automaticamente no upgrade do Limine.
- [ ] Atualizar a cópia do EFI manualmente, com verificação documentada.
- [ ] Detectar outros bootloaders automaticamente.
- [ ] Declarar entrada do Windows no menu e escolher o rótulo exibido.
- [ ] Selecionar ordem e entrada padrão de boot: ______.
- [ ] Preservar Tokyo Night na interface do Limine, com rótulo escolhido: ______.
- [ ] Preservar o comportamento atual de 1 s e menu silencioso.
- [ ] Exibir menu por mais tempo. Timeout desejado: ______ segundos.
- [ ] Usar Plymouth para splash e prompt LUKS gráfico. Tema e identidade visual: ______.
- [ ] Usar prompt de texto e exibir mensagens de diagnóstico do boot.
- [ ] Verificar hashes de arquivos de boot e sincronizar o cadastro da configuração do Limine.
- [ ] Avaliar Secure Boot, assinatura dos EFI/UKI, renovação após atualização e coexistência com Windows.
- [ ] Ter uma entrada UEFI direta para o UKI, separada do menu Limine.
- [ ] Usar zram com `zstd` e prioridade 100 como no Omarchy. Aqui o tamanho configurado equivale à RAM e o dispositivo aparece com 31,2 GiB de capacidade lógica.
- [ ] Definir outro tamanho de zram ou outro algoritmo: ______.
- [ ] Preservar a política atual de desabilitar zswap quando usar swap em zram.
- [ ] Manter swapfile em Btrfs para hibernar. O alvo e o `resume_offset` precisam ser recalculados na instalação nova.
- [ ] Manter saída para suspensão e hibernação no menu, com política de bloqueio antes de dormir.
- [ ] Configurar `power-profiles-daemon` ou usar o provedor de perfis da distro. Separar o daemon do widget de energia.
- [ ] Configurar o botão físico de energia. A política atual do logind ignora esse botão.
- [ ] Manter o atraso de até 15 s do inibidor de suspensão para permitir que o bloqueador proteja a sessão.
- [ ] Desmontar mounts FUSE no fluxo de suspensão, se os mounts usados realmente precisarem disso.
- [ ] Usar ajuste de shutdown de 5 s do Omarchy ou definir outro limite para dar tempo a serviços e gravações.

## Tela de login e sessão gráfica

**O equivalente a GDM aqui é o próprio SDDM.** `display-manager.service` aponta para `sddm.service`. Ele usa um greeter em Wayland com um Hyprland separado para a tela de login. O drop-in em uso aponta para `/usr/share/sddm/hyprland.conf`; o `.pacnew` do pacote aponta para a versão Lua do greeter. O `autologin.conf` aponta para `omarchy.desktop`, arquivo em `/usr/local/share/wayland-sessions` que chama `uwsm start -g -1 -e -D Hyprland hyprland.desktop`. **UWSM** gerencia a sessão depois da escolha do login e integra seu ambiente com systemd de usuário e D-Bus. **Hyprland** é o compositor. Nos dotfiles existe o launcher por TTY, sem configuração de greeter. [Instalador do Omarchy](https://github.com/omacom/omarchy-iso) · [UWSM](https://github.com/Vladimir-csp/uwsm) · [Guia dos dotfiles](desktop-hyprland.md)

- [ ] Instalar SDDM e oferecer escolha de sessão no login.
- [ ] Usar greeter SDDM em Wayland com Hyprland mínimo, incluindo layout do teclado e monitor do greeter.
- [ ] Usar tema simples do SDDM.
- [ ] Reproduzir a aparência do greeter atual com arte/identidade próprias.
- [ ] Usar senha no greeter mesmo depois de desbloquear o disco.
- [ ] Usar autologin inicial após destravar LUKS, como está configurado hoje.
- [ ] Lembrar o usuário anterior.
- [ ] Lembrar a sessão anterior.
- [ ] Usar outro gerenciador ou greeter, como greetd/tuigreet. Escolha: ______.
- [ ] Iniciar pelo TTY com o launcher dos dotfiles.
- [ ] Registrar uma sessão Hyprland independente no seletor do gerenciador de login.
- [ ] Gerenciar a sessão por UWSM, com ambiente Wayland, serviços de usuário e autostart XDG.
- [ ] Usar startup direto do Hyprland e escolher explicitamente como importar o ambiente no D-Bus.
- [ ] Preservar `xdg-desktop-portal-hyprland` para screencast.
- [ ] Preservar o portal GTK como file picker.
- [ ] Usar o seletor oficial de compartilhamento.
- [ ] Reproduzir o seletor de janela/tela com prévia do Omarchy.
- [ ] Decidir se a recuperação de seleção do portal deve ser pré-marcada.
- [ ] Ativar GNOME Keyring para segredos de apps.
- [ ] Desbloquear o keyring via PAM, quando houver senha de login. O fluxo Omarchy atual usa um keyring padrão sem senha e ajustes próprios no PAM.
- [ ] Manter agente SSH de sessão e escolher entre GNOME/GCR, agente de terminal ou hardware.
- [ ] Usar agente Polkit integrado ao Quickshell.
- [ ] Usar `hyprpolkitagent` como no perfil inicial.

## Hardware, daemons e políticas do sistema

O manifesto anterior cobre Ryzen 5700X3D, Radeon Navi 23, Wi-Fi/Bluetooth MT7922, Ethernet Realtek e áudio HDA. As rotinas de detecção do Omarchy também tratam GPUs NVIDIA, notebooks Intel/AMD, Apple, ARM, Surface, Framework, ASUS, Dell, Lenovo, touchpads, câmeras e outras exceções. As opções por máquina abaixo permitem pedir só o suporte aplicável. [Manifesto AMD](../system/arch/packages/desktop-amd.txt) · [Scripts de hardware](https://github.com/omacom/omarchy/tree/v4.5.0/install/hardware)

### Dispositivos e serviços

- [ ] Microcódigo AMD, firmware AMDGPU, Mesa, RADV e aceleração de vídeo para a Radeon.
- [ ] Bibliotecas AMD de 32 bits para Steam e jogos.
- [ ] Firmware MediaTek, região regulatória de Wi-Fi e NetworkManager.
- [ ] Firmware Realtek e Ethernet.
- [ ] BlueZ e reconexão de dispositivos Bluetooth conhecidos.
- [ ] Agente de pareamento com confirmação, PIN e passkey.
- [ ] Reproduzir o agente Bluetooth sem interação que o Omarchy habilita com `bt-agent -c NoInputNoOutput`.
- [ ] PipeWire, compatibilidade ALSA/PulseAudio e WirePlumber.
- [ ] Regras de prioridade e nomes das saídas analógica e HDMI/DP.
- [ ] Perfil de áudio por dispositivo, ajustes de microfone e filtros de alto-falantes por modelo.
- [ ] Suporte a webcam, permissões do portal e seleção da câmera. Cam Link e câmeras IPU são opções específicas de hardware.
- [ ] Montar dispositivos removíveis no Nautilus/GVFS ou por `udiskie`, com escolha de automount, notificações e bandeja. O Omarchy inicia `udiskie` com automount, sem notificação e sem bandeja.
- [ ] Suporte a MTP, compartilhamentos SMB e NFS no explorador. Escolha dos backends: ______.
- [ ] Impressão com CUPS, descoberta Avahi, impressoras de rede e applet de bandeja.
- [ ] Serviços de controle de notebook, tampa, dock USB-C, backlight, teclado iluminado e touchpad. Dispositivos alvo: ______.
- [ ] Drivers e quirks de outros perfis, como NVIDIA/híbrido, Intel, Apple, Surface ou ARM. Máquinas alvo: ______.
- [ ] Atualização de firmware via fwupd para os dispositivos reconhecidos.

### Rede, firewall e sessões remotas

O Omarchy instala políticas para NetworkManager, systemd-resolved, UFW e Docker. Neste host há links de habilitação para NetworkManager, BlueZ, UFW, Avahi, CUPS e resolved. A lista de escolhas inclui serviços instalados e integrações que só passam a funcionar quando habilitadas. [Configuração de sistema do Omarchy](https://github.com/omacom/omarchy/tree/v4.5.0/install/config)

- [ ] Usar systemd-resolved junto do NetworkManager, com escolha de DNS padrão.
- [ ] Detectar portal cativo e abrir a página de login de rede, usando um endpoint selecionado.
- [ ] Escolher se Wi-Fi powersave fica desativado, como no drop-in atual.
- [ ] Definir se o boot precisa aguardar rede para mounts ou serviços. O instalador novo do Omarchy mascara os serviços de espera em cenários próprios.
- [ ] Escolher política de descoberta local Avahi/mDNS e LLMNR. O drop-in do resolved desabilita os dois recursos nele. Avahi é independente.
- [ ] Manter firewall local com entrada fechada por padrão. Escolher UFW, nftables ou outra integração: ______.
- [ ] Abrir exceções de firewall só para os serviços escolhidos, como LocalSend, compartilhamento, impressão ou SSH.
- [ ] Integrar DNS e regras de encaminhamento de containers se Docker for selecionado.
- [ ] Manter o keepalive de SSH cliente e tratamento de sessões remotas.
- [ ] Ativar servidor SSH sob demanda, em rede definida.
- [ ] Usar Tailscale, widget de status e seleção de máquinas.
- [ ] Receber Taildrop automaticamente em Downloads por serviço de usuário.
- [ ] Suportar desktop remoto ou streaming com Sunshine/Moonlight, caso escolhido.
- [ ] Sincronizar data/hora com timesyncd, usando servidores definidos. O pacote instala fallback próprio e Cloudflare.
- [ ] Escolher política de portas baixas para ferramentas locais. Existe um drop-in de porta sem privilégios a partir de 80.

### Overrides, atualização e manutenção

As opções abaixo vêm de `/etc/sysctl.d`, `/etc/systemd`, `/etc/udev/rules.d`, `/etc/modprobe.d`, `/etc/tmpfiles.d` e dos hooks do pacman. O arquivo anterior de base só documentava o fluxo padrão de pacotes. [Layout dos arquivos do Omarchy](https://github.com/omacom/omarchy/blob/v4.5.0/docs/file-layout.md)

- [ ] Manter repositórios, espelhos e chaves oficiais da distro escolhida.
- [ ] Oferecer checagem de atualização em segundo plano ou só manual. Frequência: ______.
- [ ] Oferecer verificação de espaço antes de atualizar, separando raiz e ESP.
- [ ] Limpar cache do pacman por retenção de versões. Quantas: ______.
- [ ] Oferecer listagem e revisão de pacotes órfãos.
- [ ] Checar AUR/Flatpak separadamente dos pacotes oficiais, se algum deles for usado.
- [ ] Sinalizar quando kernel, compositor ou serviços precisam de reinício.
- [ ] Revisar arquivos `.pacnew` do sistema, em especial boot, greeter e initramfs.
- [ ] Pausar recarga do Hyprland durante uma transação se houver risco de reload parcial, com retomada explícita.
- [ ] Ter um wrapper de atualização que coordena snapshot, log, boot e verificação. Escolha se `pacman -Syu` continua sendo a entrada normal.
- [ ] Habilitar `systemd-oomd` para proteger a sessão sob pressão de memória. Política Omarchy no arquivo instalado: 50% por 20 s e regras para `app.slice`.
- [ ] Escolher ajustes de swap, caches e escrita do kernel. O Omarchy tem `swappiness=150`, `page-cluster=0` e limites próprios de páginas sujas.
- [ ] Ajustar inotify para 524.288 watches para IDEs e builds.
- [ ] Ajustar limites de descritores de processo no systemd. Valores no pacote: 65.536 soft e 524.288 hard.
- [ ] Avaliar scheduler de disco `kyber` por tipo de dispositivo. Existe regra udev do Omarchy que tenta aplicá-lo.
- [ ] Avaliar ajustes de TCP `bbr`/`fq`, MTU probing e política ARP conforme a rede.
- [ ] Desativar autosuspend USB somente nos dispositivos que precisarem.
- [ ] Indexar arquivos com plocate e escolher frequência e comportamento em bateria.
- [ ] Notificar crashes do journal/coredump no desktop. O serviço Omarchy já existe, e os dotfiles têm a skill para diagnóstico manual.
- [ ] Oferecer coleta de diagnóstico local com versões, serviços e logs, com controle do conteúdo compartilhado.
- [ ] Oferecer fluxo de primeiro login para Wi-Fi, Git, locale e idioma.
- [ ] Oferecer provisionamento de máquinas, configuração inicial por ISO ou snapshot de fábrica.
- [ ] Usar políticas extras de PAM/sudo apenas para ações escolhidas, por exemplo trocar fuso/locale ou operar o gerenciador de serviços. O Omarchy fornece drop-ins de sudo, limite de tentativas e regras de sessão.

## Hyprland, entrada, bloqueio e captura

**Já tem** perfil DP-3 + HDMI-A-1, perfil genérico, atalhos pessoais, gaps, regras Steam e ajustes iniciais de lock e captura. As rotinas Omarchy incluem mais estados persistentes por monitor/workspace, detecção de dispositivos e regras por aplicativo. [Defaults de Hyprland](https://github.com/omacom/omarchy/tree/v4.5.0/default/hypr) · [Perfil nos dotfiles](../hypr/.config/hypr/standalone)

### Janelas, monitores e teclado

- [ ] Perfil DP-3 a 180 Hz + HDMI-A-1 a 60 Hz, escala 1, tela direita em 1920x0.
- [ ] Perfil genérico com modo preferido e posicionamento automático para outros monitores.
- [ ] Blocos numerados por monitor, 1–10 na DP e 11–20 na HDMI; decidir comportamento ao trocar conectores.
- [ ] Hotplug, perfis por combinação de monitores e restauração após conectar um monitor.
- [ ] Espelhar ou desligar monitor interno, com recuperação automática quando a tela externa sumir.
- [ ] Atalhos HJKL, vírgula/ponto e modificadores para foco, troca, deslocamento e redimensionamento.
- [ ] Atalhos de foco e movimentação pelos números e entre monitores.
- [ ] Scratchpad com abrir, mover e mover sem seguir a janela.
- [ ] Alternar dwindle, scrolling e master por workspace.
- [ ] Acrescentar modo flutuante por workspace e lembrar o modo após login.
- [ ] Grupos de janelas, alternância de divisão, maximizar, fullscreen e pseudotile.
- [ ] Reproduzir animações e curvas do Omarchy, com toggle de redução.
- [ ] Configurar gaps, borda, cantos, sombras e blur.
- [ ] Alternar opacidade por janela e modo glassy; configurar proporção de janela única.
- [ ] Regras Steam para não dar foco aos toasts e manter cliente/lista de amigos no tiling.
- [ ] Regras de Picture-in-Picture, navegador, apps de autenticação e portais.
- [ ] Selecionar regras extras para Inkscape, JetBrains, LocalSend, Telegram, Moonlight, DaVinci, RetroArch ou outros apps usados.
- [ ] Manter ABNT2, Caps remapeado, repeat, numlock e velocidade/aceleração do mouse.
- [ ] Alternar layouts, escolher tecla e exibir nome atual.
- [ ] Suporte a XCompose, Fcitx5 e métodos de entrada adicionais. Idiomas: ______.
- [ ] Configurar gestos, toque e entrada por dispositivo caso se aplique.
- [ ] Reproduzir atalhos de acessibilidade, zoom e ajuste de escala.
- [ ] Mostrar lista pesquisável de atalhos ativos do Hyprland.

### Lock, idle e luz noturna

- [ ] Manter bloqueio por senha com Hyprlock, como no protótipo.
- [ ] Reproduzir lock integrado ao Quickshell, com PAM, wallpaper/blur e campos do tema.
- [ ] Configurar impressão digital só para hardware compatível, com senha como alternativa.
- [ ] Preservar o bloqueio aos 300 s. Outro valor: ______.
- [ ] Preservar o screensaver em 150 s, mesmo quando o lock vem depois.
- [ ] Apagar saídas por DPMS após tempo separado. O protótipo usa 360 s. Valor: ______.
- [ ] Bloquear antes de suspender e esperar o compositor confirmar o bloqueio.
- [ ] Despertar monitores no retorno da suspensão.
- [ ] Respeitar inibidores de idle de vídeo, jogos e apresentações.
- [ ] Suspender automaticamente após ______ minutos; definir quando estiver na tomada/bateria.
- [ ] Suspender bloqueio automático por ação temporária ou sessão remota reconhecida.
- [ ] Luz noturna manual com indicador.
- [ ] Luz noturna por horário com temperatura, transição e agenda: ______.

### Captura, gravação e compartilhamento

**Parcial.** O protótipo seleciona região com Slurp, captura todas as telas, salva e copia PNG, escolhe uma fonte pelo portal e grava com áudio padrão. O Omarchy tem menus, modos de captura e ferramentas adicionais em `omarchy-capture-*`, `omasnap` e `omacut`. [Guia de captura do Omarchy](https://github.com/omacom/omarchy/blob/v4.5.0/default/agents/skills/omarchy/capture.md)

- [ ] Screenshot por região.
- [ ] Captura de janela pela superfície escolhida.
- [ ] Captura de monitor ou todas as saídas.
- [ ] Modo inteligente que oferece janela/região conforme o contexto.
- [ ] Captura com rolagem.
- [ ] Escolher entre copiar, salvar, salvar e copiar, ou abrir editor.
- [ ] Preview e anotação de screenshot antes de salvar.
- [ ] Pasta de capturas, formato e nomes de arquivos: ______.
- [ ] OCR da região e cópia do texto.
- [ ] Ler QR code de uma região.
- [ ] Seletor de cor e cópia de hexadecimal.
- [ ] Gravar região, janela ou tela inteira pelo portal.
- [ ] Escolher FPS, resolução, codec e pasta de gravação.
- [ ] Gravar áudio da saída do desktop.
- [ ] Gravar microfone, com escolha de entrada.
- [ ] Adicionar webcam como overlay, com dispositivo, posição e tamanho.
- [ ] Mostrar indicador de gravação com ação de parar, inclusive ao mudar de monitor.
- [ ] Cortar vídeo e exportar trechos rapidamente.
- [ ] Incluir transcode rápido de vídeo/áudio e presets de exportação.
- [ ] Compartilhar arquivo por LocalSend, Taildrop ou uma opção escolhida.

## Quickshell

O shell original tem uma única instância com módulos para barra, busca, painéis, overlays e serviços. O protótipo usa o Quickshell oficial para reproduzir parte deles. Sua seleção pode combinar partes: por exemplo, manter toasts e trocar a barra, ou usar Fuzzel junto dos painéis do Quickshell. [Arquitetura do shell em 4.5.0](https://github.com/omacom/omarchy/blob/v4.5.0/docs/omarchy-shell.md) · [Catálogo de plugins](https://github.com/omacom/omarchy/blob/v4.5.0/shell/plugins/README.md) · [Configuração dos dotfiles](../quickshell/.config/quickshell/dotfiles)

### Barra e edição de layout

A configuração local usa barra opaca no topo, com altura de referência de 26 px. À esquerda ficam menu e workspaces. No centro, indicadores, relógio e, à direita dele, relógio mundial, clima e atualizações. O lado direito contém bandeja, teclado, agentes, Bluetooth, rede, áudio, monitor e energia, nessa ordem. O protótipo tem cinco grupos em QML, posição superior fixa e alguns widgets adicionais. [Barra original](https://github.com/omacom/omarchy/blob/v4.5.0/shell/plugins/bar/README.md) · [Layout dos dotfiles](../quickshell/.config/quickshell/dotfiles/BarLayout.qml)

- [ ] Barra no topo em cada monitor.
- [ ] Layout diferente por monitor ou barra apenas no monitor principal.
- [ ] Cinco grupos com centro fixo, posição e ordem personalizáveis. Ordem desejada: ______.
- [ ] Opacidade e fundo Tokyo Night com altura de 26 px. Outro valor: ______.
- [ ] Alternar fundo transparente, glassy e opaco.
- [ ] Permitir posição top, bottom, left e right, com layout vertical adequado.
- [ ] Reordenar e mover widgets ou barra por arrastar.
- [ ] Manipular posição, ordem e opções via CLI ou arquivo de layout.
- [ ] Mostrar/ocultar com atalho, e definir visibilidade em fullscreen.
- [ ] Controlar espaço reservado, margem externa, ícones, fonte e tooltips.
- [ ] Manter cada widget independente, removível sem carregar seus serviços desnecessários.
- [ ] Suportar widgets externos ou clones com manifesto, descoberta e recarga local.
- [ ] Reproduzir uma galeria de componentes QML para ajustar o visual.

### Menu de busca, apps e atalhos rápidos

**Em aberto.** Hoje `Super+Space` no Omarchy abre o menu pesquisável. Ele reúne apps e ações, busca dentro de submenus, combina configuração padrão com extensões JSONC e carrega listas de apps, fontes e outros provedores quando necessário. `Super+Alt+Space` abre uma grade de apps. Nos dotfiles `Super+Space` chama Fuzzel e os painéis têm navegação própria. [Menu e plugins de origem](https://github.com/omacom/omarchy/blob/v4.5.0/shell/plugins/menu/Menu.qml) · [Árvore de ações](https://github.com/omacom/omarchy/blob/v4.5.0/default/omarchy/omarchy-menu.jsonc)

- [ ] Launcher só de apps via Fuzzel.
- [ ] Menu integrado de apps e ações, com busca única e categorias navegáveis.
- [ ] Busca por nome, comentário, nome genérico, palavras-chave, ID de desktop e acrônimos.
- [ ] Resultados de submenus na busca, com caminho da ação e ordenação por relevância.
- [ ] Navegação por teclado, voltar um nível, fechar após selecionar, e realce da entrada atual.
- [ ] Ícones, descrições e feedback visual ao abrir app.
- [ ] Respeitar `.desktop`, categorias e apps que o usuário decidiu ocultar.
- [ ] Oferecer lista/grade de todos os apps, separada do menu das ações.
- [ ] Modo de seleção genérica estilo dmenu para scripts.
- [ ] Atalhos e menu local declarativos, mesclando extensões por chave.
- [ ] Ações condicionais conforme hardware, estado atual e programas presentes.
- [ ] Menu de aparência para tema, wallpaper, fonte, barra e opções de janela.
- [ ] Menu de ações rápidas para captura, clipboard, luz noturna, lembretes e compartilhamento.
- [ ] Menu de configuração para teclado, áudio, rede e monitores.
- [ ] Menu de sistema para bloquear, suspender, hibernar, sair, reiniciar e desligar, com confirmação por ação.
- [ ] Pesquisa de atalhos e ajuda local, com integração opcional aos atalhos de terminal/tmux.
- [ ] Entradas para instalar ou remover apps. Escolher se devem chamar o gerenciador de pacotes ou só exibir o comando.
- [ ] Entradas para diagnóstico, versão, atualização e atividades do sistema.
- [ ] Botão da barra abre menu no clique esquerdo e terminal no direito, como no original.

### Notificações e histórico

**Parcial.** Nos dotfiles há servidor D-Bus, toasts agrupados por app, ações, DND e JSON privado com os últimos 100 registros. No Omarchy, a pilha ancora no canto superior direito da tela em foco ao chegar a primeira notificação e permanece ali até esvaziar. Urgência baixa tem mínimo de 5 s, normal de 8 s, pedidos mais longos têm teto de 30 s e críticas aguardam ação. O histórico do Omarchy tem limite de 100 entradas e 24 h. Seu DND admite exceções específicas para avisos do sistema e códigos. O shell inicial dos dotfiles deixa passar qualquer urgência crítica. [Notificações no Omarchy 4.5.0](https://github.com/omacom/omarchy/blob/v4.5.0/docs/notifications.md) · [Persistência no original](https://github.com/omacom/omarchy/blob/v4.5.0/shell/plugins/notifications/Store.js)

- [ ] Usar o servidor D-Bus do Quickshell para as notificações do desktop.
- [ ] Usar daemon independente de notificações, combinável com outra barra.
- [ ] Exibir toasts com nome do app, ícone, imagem, título e mensagem.
- [ ] Definir saída: monitor em foco a cada alerta ou monitor fixado até esvaziar a pilha.
- [ ] Ajustar canto, largura e margem conforme a posição da barra.
- [ ] Agrupar pelo app, mostrar o total e expandir para interagir com cada item.
- [ ] Atualizar toast quando o app substitui o mesmo ID.
- [ ] Definir duração por urgência e respeitar timeout pedido pelo remetente. Valores: ______.
- [ ] Pausar a contagem quando o ponteiro ou teclado estiver na pilha.
- [ ] Mostrar barra de contagem e animações de entrada, saída e expansão.
- [ ] Exibir e invocar botões de ação fornecidos pelo app.
- [ ] Acionar a ação principal ou focar a janela remetente com clique.
- [ ] Dispensar individualmente ou limpar os toasts da tela.
- [ ] Navegar toasts pelo teclado, executar ações e dispensar, com atalhos que preservem vírgula/ponto para workspaces.
- [ ] Guardar histórico após reiniciar, com botão na barra e contador de novas notificações.
- [ ] Limitar histórico por quantidade e por idade. Valores: ______ entradas / ______ horas.
- [ ] Escolher o que registrar: nome do app, data, motivo de fechamento, texto e/ou ícones.
- [ ] Excluir transitórias do histórico.
- [ ] Remover itens, limpar todo o histórico e escolher se precisa de busca ou filtros.
- [ ] Detectar códigos de verificação e oferecer cópia temporária.
- [ ] Ocultar códigos e outros dados sensíveis antes de gravar o histórico.
- [ ] Salvar e restaurar o estado de Não Perturbe.
- [ ] No DND, decidir quais urgências, apps e códigos podem passar; manter histórico dos alertas silenciados.
- [ ] Mudar comportamento em jogos/fullscreen, apresentações ou gravação; esconder a superfície quando vazia.

### Workspaces, título, relógios e bandeja

- [ ] Indicador clicável de workspaces por monitor.
- [ ] Distinguir workspace vazio, ocupado, focado e ativo no outro monitor.
- [ ] Mostrar modo do workspace e alternar layout ao clicar no ativo.
- [ ] Configurar nomes, números, quantidade visível e ícones de layouts.
- [ ] Título da janela ativa, com truncamento e largura máxima.
- [ ] Ícone ou nome do app ativo junto do título.
- [ ] Espaçador configurável entre widgets.
- [ ] Relógio central no formato atual de dia da semana e hora.
- [ ] Formatos alternativos por clique, incluindo semana ISO, 12/24 h e formato vertical.
- [ ] Calendário em grade, dia atual e navegação entre meses.
- [ ] Coluna de números de semanas ISO no calendário.
- [ ] Seletor de fuso local e exibição do fuso usado.
- [ ] Relógio mundial com São Paulo, Londres, Dubai, Tóquio e Los Angeles, ou lista própria: ______.
- [ ] Visualização de fusos no globo interativo, além da lista de horários.
- [ ] Bandeja StatusNotifier com ícones e ações dos apps.
- [ ] Menu de contexto da bandeja e encaminhamento de clique secundário/scroll.
- [ ] Gaveta recolhida com chevron, revelação no hover e lista de ícones.
- [ ] Fixar, ocultar, mover e reordenar ícones da bandeja.
- [ ] Widget de idioma do teclado e Fcitx, com troca de layout por clique.

### Áudio, microfone e mídia

**Parcial.** Os dotfiles já controlam volume, fonte/saída e mídia e oferecem abertura do `pavucontrol`. O painel do Omarchy também traz mixer por app e mais interações diretamente na barra.

- [ ] Widget de volume da saída com ícone e estado de mudo.
- [ ] Scroll de volume, clique secundário para mutar e atalho de teclado.
- [ ] Slider de volume, escolher passo e teto.
- [ ] Lista de saídas de áudio e escolha do dispositivo padrão.
- [ ] Lista de entradas, fonte padrão e ganho do microfone.
- [ ] Widget separado de microfone, mute e indicador de captura em uso.
- [ ] Mixer por aplicativo com volume e roteamento de streams.
- [ ] Abrir `pavucontrol` para mixer avançado ou pôr os controles no próprio painel.
- [ ] Widget MPRIS com artista/faixa e nome do player.
- [ ] Botões play/pause, anterior/próxima, rolagem e atalhos.
- [ ] Seleção entre players, capa de álbum, posição da faixa e seek.
- [ ] OSD de volume, mudo e microfone com ajuste de posição e duração.

### Rede, Bluetooth e integrações

**Parcial.** Os painéis atuais exibem estados e encaminham a edição de conexões e pareamento a `nm-connection-editor` e Blueman. Os widgets abaixo são escolhas separadas da ativação dos serviços de rede.

- [ ] Ícone de rede com estado Ethernet, Wi-Fi, desconectado e intensidade.
- [ ] Listar redes, atualizar scan e escolher SSID no painel.
- [ ] Conectar, desconectar, esquecer perfil e informar senha pelo painel.
- [ ] Exibir banda, canal, IP e detalhes da conexão.
- [ ] Escolher DNS pelo painel, se a política de DNS permitir.
- [ ] Ação para portal cativo e painel de QR para compartilhar o Wi-Fi.
- [ ] Speed test de download/upload com provedor escolhido.
- [ ] Ícone Bluetooth com estado do rádio e toggle.
- [ ] Lista de dispositivos Bluetooth, bateria, conectar e desconectar.
- [ ] Scan e pareamento Bluetooth no painel, com confirmação quando necessária.
- [ ] Abrir Blueman para detalhes e gerenciamento.
- [ ] Widget Tailscale, com mudança de conexão, lista de máquinas e cópia de endereço.
- [ ] Widget Dropbox com status, armazenamento e arquivos recentes.
- [ ] Widget de agentes com status/limites de uso, alertas e contadores. Provedores desejados: ______.

### Monitores, energia e indicadores

- [ ] Ícone e painel de monitores, com saídas, resoluções, refresh, escala e posição.
- [ ] Abrir `nwg-displays` ou editar a disposição no painel.
- [ ] DDC/CI externo por conector validado; escolher limites e método de identificação: ______.
- [ ] Brilho interno via backlight em máquinas compatíveis.
- [ ] Controle de brilho manual na barra e nas teclas de mídia, com OSD.
- [ ] Controles de tela interna, espelhamento e escala quando houver notebook.
- [ ] Indicador de bateria com estado AC, percentual, estimativa e severidade.
- [ ] Alertas de bateria fraca e escolha dos níveis.
- [ ] Perfis economia, equilibrado e desempenho no painel.
- [ ] Estatísticas de CPU, memória, disco e tempo ligado, além de ação para abrir monitor de sistema.
- [ ] Indicador de gravação e botão de parar.
- [ ] Indicador de luz noturna.
- [ ] Indicador de DND com toggle direto.
- [ ] Indicadores de inibição de suspensão, captura/dictado ou estado remoto.
- [ ] OSD de feedback para mudanças de estado, além de volume e brilho.

### Clima, atualizações, clipboard, lembretes e dock

- [ ] Widget de clima com ícone e temperatura.
- [ ] Previsão horária/diária e condição atual em painel.
- [ ] Selecionar cidade/coordenadas, provedor, unidades e atualização automática ou manual.
- [ ] Previsão completa em notificação pelo clique secundário.
- [ ] Widget de atualizações só quando houver atualizações disponíveis.
- [ ] Lista de pacotes e contagem disponível. Escolher fonte e intervalo da consulta.
- [ ] Oferecer ação para atualizar, com indicação de andamento e reinício quando necessário.
- [ ] Histórico de clipboard de texto via Cliphist.
- [ ] Histórico de imagens com miniaturas e escolha do que persistir.
- [ ] Overlay Quickshell pesquisável para clipboard ou seletor básico via Fuzzel.
- [ ] Colar direto, copiar para depois, remover item e limpar histórico.
- [ ] Excluir senhas e itens sensíveis, escolher limite e expiração do histórico.
- [ ] Seletor emoji com busca, copiar e digitar, integrado ou via Rofimoji.
- [ ] Lembretes com tempo e mensagem, via menu ou CLI.
- [ ] Listar, cancelar e limpar lembretes, com escolha de sobrevivência ao logout.
- [ ] Dock com apps fixados e atalhos para lançar.
- [ ] Mostrar apps em execução, focar a janela e acessar a grade de apps do dock.
- [ ] Mostrar o dock só em workspaces flutuantes, ou definir outra política.
- [ ] Ocultação em fullscreen, autohide, posição e ordenação por arrastar.
- [ ] Painel de teste de velocidade de disco.
- [ ] Overlay de seleção de wallpaper e tema com prévias e navegação por teclado.
- [ ] Serviço de wallpaper com transições, menu por clique e seleção por monitor.
- [ ] Animação de entrada da sessão ou fundo imediato.

## Tema, fontes e integração entre aplicativos

**Já tem** um módulo opcional com valores do Tokyo Night ativo, fonte JetBrainsMono Nerd Font, cursor Adwaita 24, fragmentos pro compositor e shell, e cópia local do wallpaper. O Omarchy tem templates para muito mais consumidores, em `default/themed`, e materializa o resultado em `~/.local/state/omarchy/current/theme`. [Templates de tema](https://github.com/omacom/omarchy/tree/v4.5.0/default/themed) · [Guia do tema local](tema-e-mise.md)

- [ ] Preservar o Tokyo Night e os ajustes de bordas, fundo, destaque e contraste.
- [ ] Reutilizar o wallpaper Liftoff Sunset via arquivo local ou usar outro asset: ______.
- [ ] Preservar a fonte da barra, fonte mono, fontes de ícones e emoji. Fontes e tamanhos: ______.
- [ ] Preservar cursor Adwaita e tamanho 24 ou escolher outro: ______.
- [ ] Aplicar paleta separadamente ao Hyprland e ao Quickshell.
- [ ] Aplicar paleta à tela bloqueada, ao greeter ou ao Plymouth, com decisões visuais separadas.
- [ ] Aplicar tema GTK/Qt, variante claro/escuro, ícones e preferências do explorador.
- [ ] Aplicar tema ao Ghostty, Foot, Kitty ou Alacritty quando o terminal for escolhido.
- [ ] Aplicar tema ao prompt do shell, tmux, btop ou fastfetch.
- [ ] Aplicar tema ao editor, navegador ou Obsidian. Apps alvo: ______.
- [ ] Permitir múltiplas paletas e troca explícita sem reescrever preferências pessoais.
- [ ] Recarregar automaticamente só os apps escolhidos após trocar tema.
- [ ] Suportar papéis de parede por saída, rotação, preview e transições.
- [ ] Preservar hooks locais após login, troca de tema ou wallpaper, com origem e destino documentados.

## Ferramentas, aplicativos e defaults

A primeira entrega tem apenas GNOME Calculator e zoxide como apps confirmados. O Omarchy fornece templates de terminal, Git, Lazygit, tmux, Btop, imv, navegador, portais e WirePlumber, além de comandos de instalação e remoção opcionais. O catálogo local registra os aplicativos que a máquina de fato usa como padrão. [Templates distribuídos](https://github.com/omacom/omarchy/tree/v4.5.0/config) · [Catálogo dos dotfiles](apps-arch.md)

### Apps e associações

- [ ] GNOME Calculator, com atalho de calculadora: ______.
- [ ] zoxide no Zsh, com ou sem alias `cd`.
- [ ] Terminal padrão pelo `xdg-terminal-exec`. Hoje é Ghostty. Escolha: ______.
- [ ] Navegador padrão direto pelo XDG. Hoje o redirecionador resolve para Chromium. Escolha: ______.
- [ ] Atalho para janela privada e opção de focar navegador já aberto.
- [ ] Explorador gráfico padrão. Hoje é Nautilus. Escolha: ______.
- [ ] Abrir explorador na home, na pasta do terminal ou na pasta do arquivo em foco.
- [ ] Yazi com módulo manual, mantendo sua associação de explorador separada.
- [ ] KiCad como instalação manual, com bibliotecas selecionadas.
- [ ] PDF, imagens, vídeo e áudio. Hoje Evince, imv e mpv. Escolhas: ______.
- [ ] Editor de texto e associações MIME, incluindo Neovim ou editor gráfico: ______.
- [ ] Suporte a web apps e TUIs lançáveis somente para itens escolhidos.
- [ ] Políticas Chromium/Firefox, integrações de contas e extensões apenas quando escolhidas.
- [ ] Ações de integração no Nautilus, como abrir terminal, compartilhar e manipular arquivos.

### Shell, desenvolvimento e jogos

- [ ] Zsh e plugins atuais dos dotfiles ou reaproveitar aliases/funções úteis do Bash do Omarchy.
- [ ] Histórico de comandos com Atuin e busca Fzf.
- [ ] Git, Lazygit, tmux, sesh, Neovim e ferramentas de trabalho. Escolha os módulos: ______.
- [ ] Herdr e seu servidor herdando o ambiente Wayland, se usado em sessões locais/remotas.
- [ ] Manter Go/Java pelo pacman quando bastar.
- [ ] Usar mise por projeto para runtimes definidos, via `mise exec`. Projetos/runtimes: ______.
- [ ] Avaliar separadamente globals e shims do mise no login. O Omarchy os carrega via UWSM, além de drop-ins em `/etc/mise/conf.d`.
- [ ] Docker, Compose e Buildx, com socket sob demanda e escolha de acesso.
- [ ] Podman rootless como alternativa ou perfil separado.
- [ ] Auxiliares de banco de dados em containers sob demanda.
- [ ] Steam e bibliotecas de 32 bits só para a GPU selecionada.
- [ ] Lutris, Heroic, RetroArch, Battle.net e outros launchers conforme uso: ______.
- [ ] Regras, pareamento e atalhos de gamepad, incluindo botão de screenshot.
- [ ] Ditação de voz com Voxtype ou outro backend, com idioma, modelo e atalho escolhidos.
- [ ] Integrações opcionais de compartilhamento/sincronização, comunicação e streaming. Apps: ______.

### Diagnóstico e skills

- [ ] Skill portável para investigar e configurar Hyprland, Quickshell, UWSM e portais.
- [ ] Skill de crash com journal, coredumpctl e simbolização.
- [ ] Skill para criar apps Qt Quick e empacotar com ferramentas Arch.
- [ ] Integração da notificação de crash com abertura de diagnóstico sob demanda.
- [ ] Seleção de agentes, gestão de contas de ferramentas de desenvolvimento e atalhos para abrir sessões, se fizerem parte do uso.
- [ ] Comandos locais de inventário para rede, monitores, disco, bateria e diagnóstico de boot.

## Pontos que precisam de teste físico

- [ ] Testar boot normal, fallback, Windows e, se selecionado, iniciar e restaurar um snapshot.
- [ ] Testar desbloqueio de disco, login, retorno da suspensão e hibernação conforme as opções marcadas.
- [ ] Validar modo e refresh das duas saídas, hotplug, painel de brilho e suporte DDC por conector.
- [ ] Testar Ethernet, Wi-Fi, Bluetooth, microfone e alternância de áudio analógico/HDMI.
- [ ] Testar picker, gravação com finalização do MP4 e clipboard nos apps escolhidos.
- [ ] Testar busca, disponibilidade dos widgets, ações do tray e políticas de notificações na sessão independente.
