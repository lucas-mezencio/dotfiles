# Tela de login no Arch

A tela de login mantém a composição do Omarchy 4.6 com fundo escuro, marca central e campo de senha. Neste porte, o `greetd` do Arch faz a autenticação por PAM, uma instância mínima do Hyprland mostra o greeter em Quickshell e o UWSM assume a sessão do usuário. São três etapas que podem ser verificadas separadamente. O layout usa a paleta Tokyo Night e mostra `Arch Linux` como marca inicial. [Referência visual do Omarchy 4.6](https://omarchy.org/news/2026/12/omarchy-4-6/) · [greetd](https://man.archlinux.org/man/greetd.1.en) · [API do Quickshell](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Greetd/Greetd/)

Esta configuração entra depois do desbloqueio do disco. O [guia da base](base-arch-cachyos.md) cobre Limine e LUKS. A [configuração da sessão gráfica](desktop-hyprland.md) continua responsável pela tela de bloqueio, pelos atalhos e pelo layout de monitores usado depois do login.

## Preparar no Arch novo

Instale `greetd`, `hyprland`, `quickshell` e `uwsm` dos repositórios oficiais em uma atualização normal, além das dependências dos [módulos da sessão](desktop-hyprland.md). A configuração usa a API Lua do Hyprland e o módulo Greetd do Quickshell. Aplique os módulos `hypr` e `quickshell` com Stow e confirme, a partir de um TTY, que `~/.local/bin/dotfiles-hyprland desktop` inicia a sessão por conta própria. Termine essa sessão antes de testar o gerenciador de login. [Pacotes do Arch](https://archlinux.org/packages/extra/x86_64/greetd/) · [Quickshell no Arch](https://archlinux.org/packages/extra/x86_64/quickshell/)

O greeter roda como o usuário de sistema `greeter`, por isso os arquivos de login são instalados sob `/usr/local/share`, com propriedade de root. A partir da raiz do repositório, em uma instalação nova com `greetd` disponível, confira a conta e instale as cópias.

```sh
getent passwd greeter
Hyprland --verify-config --config "$PWD/system/arch/greetd/hyprland.lua"
cd system/arch/greetd
sudo install -d -m755 /usr/local/share/dotfiles-greeter
sudo install -m755 start session /usr/local/share/dotfiles-greeter/
sudo install -m644 hyprland.lua shell.qml GreeterAuth.qml GreeterView.qml \
  /usr/local/share/dotfiles-greeter/
sudo cp -a --update=none /etc/greetd/config.toml /etc/greetd/config.toml.before-dotfiles
sudo install -m644 config.toml.example /etc/greetd/config.toml
```

Em `/etc/greetd/config.toml`, os argumentos do comando `start` definem o usuário autenticado, o perfil da sessão, o layout XKB e o conector preferido. O exemplo escolhe `lucas desktop br DP-3`. Use `generic` em uma máquina que não usa o perfil de dois monitores e omita o conector para usar a primeira tela disponível. O greeter mostra a marca nas telas conectadas e mantém o formulário na tela escolhida. Se essa saída estiver desconectada, o formulário aparece na primeira disponível. A configuração usa o serviço PAM padrão do pacote e pede autenticação a cada entrada. [Formato do greetd](https://man.archlinux.org/man/greetd.5.en)

Para personalizar a marca, altere `brand` em [GreeterView.qml](../system/arch/greetd/GreeterView.qml) ou defina `logo` com um URL local como `file:///usr/local/share/dotfiles-greeter/logo.svg`. Instale a imagem e a nova cópia do QML com modo `644`. A marca em texto aparece se a imagem estiver ausente ou não carregar.

## Testar e ativar

1. Confirme que consegue entrar em um segundo TTY, por exemplo com `Ctrl+Alt+F2`, e que o primeiro TTY está livre. Teste a partir daí, sem outro gerenciador de login ativo, com `sudo systemctl start greetd.service`.
2. Confira a marca, o teclado ABNT2, uma senha incorreta seguida da correta, o carregamento do perfil escolhido e o retorno à tela de login ao encerrar a sessão pelo UWSM. Em duas telas, confira em qual delas aparece o formulário e repita o teste com a saída preferida desconectada.
3. Depois que o teste passar, habilite o serviço com `sudo systemctl enable greetd.service`. O Arch normalmente já inicia em `graphical.target`. Confira com `systemctl get-default` se o sistema continuar entrando no console.

Se o teste falhar, volte ao segundo TTY. O journal registra a instância mínima do Hyprland, o Quickshell e o lançamento da sessão com identificadores distintos.

```sh
sudo journalctl -b -u greetd.service
sudo journalctl -b -t dotfiles-greeter -t dotfiles-session
```

Para voltar ao login de console, pare e desabilite o serviço a partir desse TTY, restaure o TOML guardado na instalação e inicie o getty do primeiro TTY.

```sh
sudo systemctl disable --now greetd.service
sudo cp -a /etc/greetd/config.toml.before-dotfiles /etc/greetd/config.toml
sudo systemctl start getty@tty1.service
```
