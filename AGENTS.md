# Dotfiles

- Cada módulo é um pacote GNU Stow com destino em `$HOME`. O usuário escolhe quais módulos aplicar em cada máquina.
- O objetivo é usar Arch com Hyprland e Quickshell, mantendo as configurações do desktop neste repositório e seguindo o fluxo normal de atualização de pacotes do Arch.
- Ao trazer algo do Omarchy, preserve o comportamento desejado, registre a origem e documente as dependências que ainda precisam da distro.
- Ao alterar um módulo, simule a aplicação com `stow -n -v -t "$HOME" nome-do-modulo`.
