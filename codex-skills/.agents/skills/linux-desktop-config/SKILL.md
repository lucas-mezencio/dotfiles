---
name: linux-desktop-config
description: >-
  Investigue e ajuste um desktop Linux com Hyprland e Quickshell. Use para
  atalhos, regras de janela, monitores, entrada, temas, barra, widgets,
  notificações, luz noturna, bloqueio, captura ou integração da sessão com
  systemd, PipeWire e os portais Wayland.
license: MIT
---

# Desktop Linux com Hyprland e Quickshell

## Localize a configuração efetiva

- Descubra a sessão, as versões e a configuração que o processo está usando. O Hyprland aceita um arquivo com `--config`. O `qs list` mostra as instâncias do Quickshell e seus caminhos. A localização padrão das configurações do usuário é `${XDG_CONFIG_HOME:-$HOME/.config}`.
- Se a configuração estiver ligada por Stow, resolva o caminho com `readlink -f`, leia as instruções do repositório e edite a versão mantida ali. Diretórios em `/usr` costumam pertencer a pacotes e servem de referência. Use `pacman -Qo` para conferir quem fornece um binário ou arquivo.
- Confira a API da versão instalada antes de escrever regras, despachos ou componentes QML. A passagem da configuração legada do Hyprland para Lua também altera como módulos e regras são declarados. [Wiki do Hyprland](https://wiki.hypr.land/) · [Quickshell](https://quickshell.org/docs/)

## Hyprland

Em uma sessão ativa, comece pela consulta que corresponde à mudança.

```bash
hyprctl version
hyprctl -j monitors all
hyprctl -j binds
hyprctl -j activewindow
hyprctl -j devices
hyprctl configerrors
```

- **Monitores.** Use o modo e a escala anunciados pela saída, preserve posições e escalas das outras saídas e teste o perfil genérico ao desconectar um monitor. As posições usam a geometria lógica após a escala e a transformação.
- **Atalhos.** Compare tecla, modificadores e contexto com os atalhos efetivos antes de substituir um. Confira o argumento do despachante na versão instalada, sobretudo em ações relativas a workspace ou monitor.
- **Regras de janela.** Obtenha `class`, `initialClass`, `title` e o tipo de janela com `hyprctl -j clients` ou `activewindow`. Um terminal, um diálogo e um toast do mesmo aplicativo podem compartilhar a classe. Use o critério mais específico que corresponda ao comportamento pedido.
- **Entrada e aparência.** Consulte `hyprctl -j getoption` com o nome da opção para verificar valores efetivos. Ajuste a preferência perto do perfil de tela, de entrada ou de tema que já a controla.

Com o caminho da configuração em `config`, valide o arquivo de entrada e os módulos pelo próprio compositor.

```bash
Hyprland --verify-config --config "$config"
```

Se a mudança modifica a sessão do usuário, considere o recarregamento automático, confirme a instância que receberá `hyprctl reload` e confira `hyprctl configerrors`. Teste a janela, o atalho ou a saída que motivou a alteração. Para outra configuração ou outra sessão, a validação isolada vem antes da aplicação.

## Quickshell e serviços da sessão

Leia [barra, widgets e notificações](references/quickshell.md) para alterar um componente QML ou diagnosticar a instância. Leia [serviços, portais e captura](references/session.md) para lock, idle, luz noturna, compartilhamento de tela e captura.
