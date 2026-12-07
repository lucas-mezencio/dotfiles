# Skills portáveis para o Codex

O módulo opcional `codex-skills` instala quatro skills de usuário em `~/.agents/skills`. Cada uma tem nome próprio para coexistir com os links do Omarchy. [Localização das skills no Codex](https://developers.openai.com/codex/skills)

```sh
mkdir -p "$HOME/.agents/skills"
stow -n -v -t "$HOME" codex-skills
stow -v -t "$HOME" codex-skills
```

Criar o diretório primeiro deixa o Stow ligar cada skill separadamente, inclusive em um usuário novo. Se as skills ainda não aparecerem depois de aplicar o módulo, reinicie o Codex.

| Skill | Uso | Dependências conforme a tarefa |
|---|---|---|
| [`$migrate-linux-desktop`](../codex-skills/.agents/skills/migrate-linux-desktop/SKILL.md) | Retomar o inventário, identificar o que a sessão realmente usa e migrar uma função de cada vez | Git, Stow e ferramentas de leitura do desktop. No Arch, `pacman` para inspeção de pacotes |
| `$linux-desktop-config` | Investigar a configuração efetiva, validar Hyprland, ajustar barra e widgets, diagnosticar a sessão | `hyprland`, `quickshell`, `systemd` e `dbus`. Para as respectivas funções, portais XDG, PipeWire e WirePlumber, `hypridle`, `hyprlock`, `hyprsunset`, `libnotify`, `grim`, `slurp`, `wl-clipboard`, `cliphist` ou `gpu-screen-recorder` |
| `$diagnose-linux-crash` | Correlacionar crash, journal, versões e pilhas de todas as threads | `systemd` para `coredumpctl` e `journalctl`, `procps-ng` para `free` e `gdb` para simbolizar. Símbolos dependem do build e podem vir do debuginfod do Arch |
| [`$build-qt-quick-app`](../codex-skills/.agents/skills/build-qt-quick-app/SKILL.md) | Adaptar um aplicativo ao tema e à sessão ou montar uma interface Qt Quick sobre um backend local | `base-devel`, `qt6-base` e `qt6-declarative` para o exemplo. `qt6-wayland` para Wayland, `desktop-file-utils` para validar lançadores e `pacman` para `makepkg` |

As dependências pertencem ao sistema em que a tarefa for executada. O Stow só aplica os arquivos das skills.

Para retomar esta migração numa nova conversa, abra o repositório e diga `Use $migrate-linux-desktop para continuar a migração para Arch. Reaproveite o trabalho que já está no repositório e porte o próximo recurso útil que falta.` Para um app específico, use `$build-qt-quick-app` e descreva as ações que quer preservar e onde o app deve aparecer.

## Origem e escolhas da adaptação

As skills de configuração, crashes e Qt Quick partiram das skills distribuídas no Omarchy `4.5.0-3`. A de migração foi escrita para retomar o trabalho de extração deste repositório. [Aviso MIT](../codex-skills/.agents/skills/LICENSE.omarchy) · [Licença original](https://github.com/omacom/omarchy/blob/v4.5.0/LICENSE)

- O desktop usa as ferramentas de cada componente, a sessão efetiva e a configuração mantida nos dotfiles. A integração de um widget com tema, layout ou serviço usa os pontos declarados pela configuração que estiver em execução. [Skill de desktop de origem](https://github.com/omacom/omarchy/tree/v4.5.0/default/agents/skills/omarchy)
- O diagnóstico preserva a inspeção de cores, símbolos e eventos anteriores à falha. A origem usava um observador de crashes e filtros próprios. A adaptação trabalha com `systemd-coredump` e pode preparar um relato para o mantenedor do componente identificado. [Skill de diagnóstico de origem](https://github.com/omacom/omarchy/tree/v4.5.0/default/agents/skills/diagnose-crash)
- O fluxo de apps preserva o projeto C++/QML com `qmake6`, o Qt em modo offscreen e a receita Arch. Tema, locale e integração com arquivos passam pelas APIs do Qt e pela sessão do usuário. A publicação segue o projeto que estiver sendo desenvolvido. [Skill de apps de origem](https://github.com/omacom/omarchy/tree/v4.5.0/default/agents/skills/omarchy-app)

## Pontos para a instalação nova

- Testar a descoberta das skills num usuário novo com o módulo aplicado e sem os links da distro.
- Decidir, se notificações automáticas de crash fizerem falta, entre adicionar um observador independente e consultar o journal sob demanda.
