# Serviços de sessão, portais e captura

## Serviços e mudança de configuração

Localize o processo ou a unidade que consome o arquivo. O Hyprland valida a própria configuração. `hypridle.conf`, `hyprlock.conf`, `hyprsunset.conf` e `xdph.conf` pertencem aos respectivos programas e têm ciclos de recarga diferentes.

```bash
systemctl --user list-units --type=service --state=running
systemctl --user cat "$unit"
journalctl --user -b -u "$unit" --lines 80 --no-pager
```

- O Hypridle trata os eventos de inatividade do compositor, e o Hyprlock desenha a tela bloqueada. Confira separadamente o disparo manual, o timeout e a retomada da tela. O comando para bloquear pode passar por `loginctl lock-session` quando o Hypridle tem uma ação para o evento de bloqueio.
- O Hyprsunset precisa da sua própria instância. Confira a unidade ou o autostart. Em uma sessão que usa Hyprsunset, consulte `hyprctl hyprsunset profile` e confira a versão antes de testar alterações de temperatura. [Hyprsunset](https://wiki.hypr.land/0.56.0/hypr-ecosystem/hyprsunset/)
- Descubra quem gerencia cada processo antes de alterar autostart ou configurar um serviço `systemd --user`. Vincule componentes gráficos ao ciclo de vida do alvo de sessão já usado. Para um comando periódico que o usuário pediu, um timer de usuário permite ver a agenda e os logs sem depender de um hook de outra distro.

## Portais e compartilhamento de tela

```bash
journalctl --user -b --no-pager \
  -u xdg-desktop-portal.service \
  -u xdg-desktop-portal-hyprland.service \
  -u xdg-desktop-portal-gtk.service
systemctl --user show-environment | grep -E '^(XDG_CURRENT_DESKTOP|WAYLAND_DISPLAY|HYPRLAND_INSTANCE_SIGNATURE)='
wpctl status
```

Confira os arquivos `*-portals.conf`, o desktop efetivo e a escolha dos backends. No Hyprland, o backend Hyprland oferece captura e compartilhamento de tela, e o GTK pode atender seletores de arquivo. Verifique o seletor e o stream PipeWire no aplicativo afetado. Reiniciar o portal interrompe sessões de compartilhamento em andamento. [Portais XDG](https://flatpak.github.io/xdg-desktop-portal/docs/) · [Portal do Hyprland](https://github.com/hyprwm/xdg-desktop-portal-hyprland)

## Captura e clipboard

Para ajustar um atalho, descubra primeiro se o repositório já centraliza captura e seleção. Em captura de região com `grim` e `slurp`, passe a geometria como um argumento e trate o cancelamento antes de criar um arquivo ou mudar o clipboard.

```bash
region=$(slurp) || exit
grim -g "$region" - | wl-copy --type image/png
```

Para uma tela inteira, use o conector confirmado em `hyprctl monitors` e a opção `-o` do `grim`. Consulte a lista e os tipos do `cliphist` antes de mudar a forma de recuperar o clipboard. Para gravar, confira a saída e o áudio escolhidos no `gpu-screen-recorder`. Valide o arquivo resultante abrindo uma gravação curta e confirme que a sessão não deixou outro gravador em execução.
