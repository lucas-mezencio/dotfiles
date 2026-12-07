# Base do desktop em Arch

Os manifestos e exemplos ficam em [`system/arch`](../system/arch). A primeira instalação usa Arch com o kernel oficial `linux`. A imagem de recuperação usa o mesmo kernel. A comparação com CachyOS fica para depois do teste no hardware. Os módulos Stow do desktop são aplicados ao usuário depois que o sistema já inicia.

## Pacotes e hardware

| Manifesto | Uso |
|---|---|
| [`base.txt`](../system/arch/packages/base.txt) | Arch x86_64 com kernel `linux`, Limine UEFI, `mkinitcpio`, LUKS2, Btrfs e GNU Stow |
| [`desktop-amd.txt`](../system/arch/packages/desktop-amd.txt) | Firmware, drivers em espaço de usuário, rede e áudio deste desktop |
| [`gaming-amd.txt`](../system/arch/packages/gaming-amd.txt) | OpenGL e RADV de 32 bits para Steam e jogos, se escolhidos. Requer `[multilib]` no Arch |

| Dispositivo inventariado | Driver do kernel | Suporte no manifesto |
|---|---|---|
| Ryzen 7 5700X3D | CPU x86_64 com AES | `amd-ucode` |
| Radeon Navi 23 `1002:73ff` | `amdgpu` | `linux-firmware-amdgpu`, `mesa`, `vulkan-radeon` |
| Wi-Fi MediaTek MT7922 `14c3:7922` | `mt7921e` | `linux-firmware-mediatek`, `networkmanager`, `wireless-regdb` |
| Bluetooth da MT7922 `13d3:3585` | `btusb` | `linux-firmware-mediatek`, `bluez`, `bluez-utils` |
| Ethernet Realtek RTL8111H `10ec:8168` | `r8169` | `linux-firmware-realtek`, `networkmanager` |
| Áudio analógico AMD e HDMI/DP da Radeon | `snd_hda_intel` | `pipewire`, `pipewire-audio`, `pipewire-alsa`, `pipewire-pulse`, `wireplumber`, `alsa-utils` |
| Lexar SSD NM620 512 GB e Kingston SA400S37480G | `nvme` e `ahci` | Módulos do kernel |

O Omarchy 4.5.0-3 detecta a GPU em `install/hardware/vulkan.sh` e seleciona o RADV para AMD. A rotina `nvidia.sh` só instala o driver quando há hardware correspondente. `install/omarchy-other.packages` reúne pacotes para o espelho da ISO, inclusive `linux-firmware` e as bibliotecas NVIDIA. Nesta máquina, `pacman -Qi` mostrou `linux-firmware` como instalação explícita e `nvidia-utils` e `lib32-nvidia-utils` como dependências instaladas. O manifesto seleciona diretamente os provedores AMD, inclusive os de 32 bits antes de instalar Steam, caso se opte por ele. [Detecção de GPU do Omarchy](https://github.com/omacom/omarchy/tree/v4.5.0/install/hardware) · [Manifesto da ISO](https://github.com/omacom/omarchy/blob/v4.5.0/install/omarchy-other.packages)

Os firmwares Navi 23 `dimgrey_cavefish`, MT7922 Wi-Fi e Bluetooth, e RTL8168H foram conferidos com `pacman -Qo`. Os pacotes selecionados cobrem esses arquivos. [AMDGPU](https://archlinux.org/packages/core/any/linux-firmware-amdgpu/files/) · [MediaTek](https://archlinux.org/packages/core/any/linux-firmware-mediatek/files/) · [Realtek](https://archlinux.org/packages/core/any/linux-firmware-realtek/files/)

## Arch puro

### Preparação do disco e instalação

Inicie a ISO do Arch em modo UEFI e confirme o destino com `lsblk -o NAME,MODEL,TRAN,SIZE,TYPE,FSTYPE,MOUNTPOINTS` e `ls -l /dev/disk/by-id`. O **Lexar SSD NM620 512 GB** é o disco Linux. Preserve o **Kingston SA400S37480G**, que tem o Windows e sua própria ESP. A ESP do Lexar tem 2 GiB na máquina atual, um tamanho que comporta os dois initramfs do exemplo. Os comandos de formatação abaixo são para uma instalação limpa em partições selecionadas após o backup. [Guia de instalação do Arch](https://wiki.archlinux.org/title/Installation_guide)

No Lexar, use GPT com uma ESP do tipo EFI System e uma partição para o contêiner LUKS. Na ISO, abra Bash como root e use a mesma sessão até entrar no `arch-chroot`. Atribua a `esp` e `root_luks` os caminhos `/dev/disk/by-id/` das duas partições escolhidas. Os caminhos de exemplo precisam ser preenchidos antes de executar o bloco.

```bash
esp=/dev/disk/by-id/PREENCHER_ID_DA_ESP_LINUX
root_luks=/dev/disk/by-id/PREENCHER_ID_DA_PARTICAO_LUKS

lsblk -o NAME,MODEL,SIZE,TYPE,FSTYPE,MOUNTPOINTS "$esp" "$root_luks"
loadkeys br-abnt2
```

Confira o layout em uma linha de comando antes de definir a senha. Na ISO, como root, formate a ESP Linux e crie o contêiner e os subvolumes. As montagens seguem o Btrfs atual, inclusive `/home`, o cache do pacman e os logs em subvolumes próprios. [Manual do cryptsetup](https://man.archlinux.org/man/cryptsetup.8.en) · [Manual do Btrfs](https://btrfs.readthedocs.io/en/stable/btrfs-subvolume.html)

```bash
(
    set -e
    lsblk "$esp" "$root_luks"
    mkfs.fat -F 32 "$esp"
    cryptsetup luksFormat --type luks2 "$root_luks"
    cryptsetup open "$root_luks" cryptroot
    mkfs.btrfs /dev/mapper/cryptroot

    mount /dev/mapper/cryptroot /mnt
    btrfs subvolume create /mnt/@
    btrfs subvolume create /mnt/@home
    btrfs subvolume create /mnt/@pkg
    btrfs subvolume create /mnt/@log
    umount /mnt

    mount -o subvol=@,compress=zstd:3 /dev/mapper/cryptroot /mnt
    mount --mkdir -o subvol=@home /dev/mapper/cryptroot /mnt/home
    mount --mkdir -o subvol=@pkg /dev/mapper/cryptroot /mnt/var/cache/pacman/pkg
    mount --mkdir -o subvol=@log /dev/mapper/cryptroot /mnt/var/log
    mount --mkdir "$esp" /mnt/boot
    findmnt --submounts /mnt
)
```

Com este repositório acessível na ISO, aponte `repo` para ele e use Bash para ler os manifestos. Revise a saída do `genfstab` antes de gravar em uma instalação nova. [Manual do pacstrap](https://man.archlinux.org/man/pacstrap.8) · [Manual do genfstab](https://man.archlinux.org/man/genfstab.8)

```bash
repo=/caminho/para/dotfiles
mapfile -t base_packages < "$repo/system/arch/packages/base.txt" &&
    mapfile -t desktop_packages < "$repo/system/arch/packages/desktop-amd.txt" &&
    pacstrap -K /mnt "${base_packages[@]}" "${desktop_packages[@]}"

genfstab -U /mnt
```

Grave o `fstab` uma vez com `genfstab -U /mnt > /mnt/etc/fstab`. Siga o guia do Arch para relógio, locale, hostname, senha e usuário. Defina `KEYMAP=br-abnt2` no `/mnt/etc/vconsole.conf`, como na máquina atual.

### Initramfs e menu do Limine

O arquivo [`mkinitcpio-luks.conf`](../system/arch/mkinitcpio-luks.conf) usa os hooks `systemd`, `sd-vconsole` e `sd-encrypt`. O `microcode` do mkinitcpio inclui o microcódigo AMD no início do initramfs. O [`linux.preset`](../system/arch/linux.preset) gera a imagem normal e a de recuperação sem `autodetect`, ambas para o mesmo kernel. A segunda inclui módulos de outras máquinas e pode emitir avisos de firmware para dispositivos que este desktop não tem. [Configuração padrão do mkinitcpio](https://github.com/archlinux/mkinitcpio/blob/master/mkinitcpio.conf) · [Preset upstream](https://github.com/archlinux/mkinitcpio/blob/master/mkinitcpio.d/example.preset)

Ainda na ISO, com os sistemas de arquivos montados, copie os exemplos. Use a saída de `cryptsetup luksUUID` para substituir `@LUKS_UUID@` nas duas linhas do Limine. A raiz será montada em `/dev/mapper/cryptroot` no subvolume `@`. [Parâmetros de desbloqueio do systemd](https://www.freedesktop.org/software/systemd/man/latest/systemd-cryptsetup-generator.html)

```bash
mountpoint -q /mnt/boot &&
    install -Dm0644 "$repo/system/arch/mkinitcpio-luks.conf" /mnt/etc/mkinitcpio.conf.d/90-luks-root.conf &&
    install -Dm0644 "$repo/system/arch/linux.preset" /mnt/etc/mkinitcpio.d/linux.preset &&
    install -Dm0644 "$repo/system/arch/limine.conf" /mnt/boot/limine.conf &&
    cryptsetup luksUUID "$root_luks" &&
    arch-chroot /mnt
```

No chroot, a ESP Linux deve estar montada em `/boot`. As instruções usam o binário EFI oficial do Arch em uma instalação com Secure Boot desativado. Defina `disk` como o caminho `/dev/disk/by-id/` do disco inteiro e substitua `1` pelo número da ESP, caso ela esteja em outra posição. [Arquivos do pacote oficial](https://archlinux.org/packages/extra/x86_64/limine/files/) · [Manual do efibootmgr](https://man.archlinux.org/man/efibootmgr.8.en) · [Limine e Secure Boot](https://github.com/Limine-Bootloader/Limine/blob/v12.x/USAGE.md)

```bash
disk=/dev/disk/by-id/PREENCHER_ID_DO_DISCO_LINUX
findmnt --mountpoint /boot
lsblk -o NAME,MODEL,TYPE,FSTYPE,MOUNTPOINTS "$disk"

mountpoint -q /boot && test -b "$disk" &&
    mkinitcpio -P &&
    install -Dm0644 /usr/share/limine/BOOTX64.EFI /boot/EFI/arch-limine/BOOTX64.EFI &&
    efibootmgr --create --disk "$disk" --part 1 --label 'Arch Linux' --loader '\EFI\arch-limine\BOOTX64.EFI' &&
    systemctl enable NetworkManager.service bluetooth.service
```

O [`limine.conf`](../system/arch/limine.conf) usa Tokyo Night e exibe o menu por cinco segundos. A entrada normal vem primeiro e aponta para o kernel e o initramfs do Arch na ESP. O nome e o tempo de espera podem ser ajustados durante a instalação. [Configuração do Limine](https://github.com/Limine-Bootloader/Limine/blob/v12.x/CONFIG.md) · [Tokyo Night](https://github.com/tokyo-night/tokyo-night-vscode-theme)

### Atualização do EFI e Windows

Confirme em `findmnt --mountpoint /boot` que a FAT32 do Lexar está montada antes de `pacman -Syu`. Os hooks do `mkinitcpio` atualizam o kernel e as duas imagens nessa montagem. Quando o pacote `limine` atualizar, compare o binário da ESP com `/usr/share/limine/BOOTX64.EFI` usando `cmp`. Com a ESP montada, atualize a cópia com `sudo install -Dm0644 /usr/share/limine/BOOTX64.EFI /boot/EFI/arch-limine/BOOTX64.EFI`. A entrada existente do firmware continua apontando para esse caminho.

O menu UEFI da placa-mãe pode iniciar o Windows na ESP do Kingston. Para manter a escolha no Limine, descomente o bloco Windows no [modelo](../system/arch/limine.conf) e coloque o `PARTUUID` da ESP do Kingston, conferido com `lsblk -o NAME,MODEL,FSTYPE,PARTUUID`. O menu em uso já chama o carregador `/EFI/Microsoft/Boot/bootmgfw.efi` na ESP separada do Windows. [Caminhos e chainloading do Limine](https://github.com/Limine-Bootloader/Limine/blob/v12.x/CONFIG.md)

```text
/Windows 11
    protocol: efi
    path: guid(PARTUUID_DA_ESP_DO_KINGSTON):/EFI/Microsoft/Boot/bootmgfw.efi
```

## Hibernação e zram

Zram é um dispositivo comprimido que vive na própria RAM. Como swap, ajuda quando a RAM aperta. A hibernação precisa de armazenamento que sobreviva ao desligamento. Para este desktop com 32 GiB de RAM, comece com um swapfile criptografado de 32 GiB, se houver espaço. Ajuste o tamanho se precisar hibernar com mais memória em uso. [Zram](https://wiki.archlinux.org/title/Zram) · [Hibernação no Arch](https://wiki.archlinux.org/title/Power_management/Suspend_and_hibernate#Hibernation)

Após o primeiro boot no Arch novo, monte a raiz do Btrfs para criar `@swap`, monte esse subvolume em `/swap` e crie o arquivo ali. Isso deixa o swap ativo fora dos snapshots de `@` e `@home`. Use o nome do dispositivo desbloqueado que você escolheu na instalação.

```bash
sudo mkdir -p /mnt
sudo mount -o subvolid=5 /dev/mapper/cryptroot /mnt
sudo btrfs subvolume create /mnt/@swap
sudo umount /mnt
sudo mkdir -p /swap
sudo mount -o subvol=@swap /dev/mapper/cryptroot /swap
sudo btrfs filesystem mkswapfile --size 32G /swap/swapfile
sudo swapon /swap/swapfile
sudo btrfs inspect-internal map-swapfile -r /swap/swapfile
```

Acrescente as duas entradas abaixo ao `/etc/fstab` para persistir a montagem e a swap.

```fstab
/dev/mapper/cryptroot /swap btrfs subvol=@swap 0 0
/swap/swapfile none swap defaults 0 0
```

Na entrada normal do Limine, acrescente `resume=/dev/mapper/cryptroot resume_offset=VALOR` à linha `cmdline`, usando o número retornado pelo Btrfs. O initramfs com `systemd` destrava o volume antes da retomada. Recalcule o offset se recriar o swapfile. Reinicie com a nova linha e teste uma retomada com `systemctl hibernate` antes de depender dela. Deixe a entrada de recuperação sem os parâmetros de retomada. [Swapfiles do Btrfs](https://btrfs.readthedocs.io/en/stable/Swapfile.html) · [Gerador de retomada do systemd](https://www.freedesktop.org/software/systemd/man/latest/systemd-hibernate-resume-generator.html)

## Snapshots do sistema e da home

O perfil inicial mantém um snapshot numerado de `@` e um de `@home`, sem snapshots automáticos por hora. Edite [`retention.conf`](../system/arch/snapshots/retention.conf) para ajustar a quantidade ou comente `home` se quiser só a raiz. A configuração vale para a limpeza por número. Snapshots feitos sem um algoritmo de limpeza têm retenção manual. O script aplica a política nos perfis existentes e a limpeza ocorre separadamente pelo timer. [Retenção do Snapper](https://man.archlinux.org/man/snapper-configs.5.en#NUMBER_CLEANUP)

Depois de instalar `snapper` na instalação nova, crie os perfis uma vez e aplique a política na raiz dos dotfiles.

```bash
sudo snapper -c root create-config /
sudo snapper -c home create-config /home
sudo system/arch/snapshots/apply-retention
sudo systemctl enable --now snapper-cleanup.timer

sudo snapper -c root create --cleanup-algorithm number --description 'Antes de atualizar o sistema'
sudo snapper -c home create --cleanup-algorithm number --description 'Checkpoint pessoal'
```

Um snapshot de `@home` serve para recuperar arquivos daquele volume. As entradas de recuperação do Limine apontam para snapshots da raiz. Se decidir ligar esse menu no Arch novo, preserve uma cópia da configuração do Limine e siga o modo manual do `limine-snapper-sync` do AUR. A integração manual precisa reconhecer a entrada Arch atual e a ESP onde ficam o kernel e o initramfs. Limite a entrada a um snapshot da raiz, inicialize por ela uma vez e confira como funciona o rollback antes de depender dele. [Integração com Snapper no Limine](https://wiki.archlinux.org/title/Limine#Snapper_snapshot_integration_for_Btrfs) · [Manual da integração](https://gitlab.com/Zesko/limine-snapper-sync/-/blob/master/README.md)

Os snapshots compartilham o SSD. Para recuperar dados se o SSD falhar, tenha também uma cópia em outro destino.

## Validação da instalação

1. Com a ESP montada, confirme que `/boot/vmlinuz-linux`, `/boot/initramfs-linux.img` e `/boot/initramfs-linux-fallback.img` existem. Use `lsinitcpio -l` nas duas imagens para conferir `AuthenticAMD.bin`, `fsck.btrfs` e `systemd-cryptsetup`. Revise `/boot/limine.conf` para confirmar que as duas entradas têm o UUID LUKS real e use `efibootmgr -v` para conferir a entrada.
2. Inicie pelas duas entradas e teste a senha no layout ABNT2. Na sessão, `findmnt --target /` deve mostrar Btrfs em `cryptroot` com `subvol=/@`. Repita um boot após a primeira atualização normal. Confira também o Windows pelo caminho que escolheu.
3. Teste Ethernet e Wi-Fi com `nmcli device status` e conecte um periférico com `bluetoothctl`. Em `wpctl status`, verifique o áudio analógico, a entrada de microfone e a saída HDMI/DP. Faça um teste de reprodução em cada saída.
4. Em uma sessão gráfica, use `glxinfo -B` do pacote `mesa-utils` e `vulkaninfo --summary` do pacote `vulkan-tools` para conferir a Radeon em OpenGL e Vulkan. Se instalar o manifesto de jogos, confira `pacman -Q lib32-mesa lib32-vulkan-radeon` antes de instalar Steam.
