# Barra, widgets e notificações

## Instância e configuração

Use `qs --version` e `qs list` antes de atribuir o comportamento a um arquivo. Para logs, escolha a instância por ID ou o caminho exato da configuração. Uma configuração pode rodar em mais de uma sessão. [Guia do Quickshell](https://quickshell.org/docs/)

```bash
qs log --id "$instance" --tail 80
systemctl --user status "$unit"
journalctl --user -b -u "$unit" --lines 80 --no-pager
busctl --user status org.freedesktop.Notifications
```

Use uma instância por sessão. Veja quem já possui `org.freedesktop.Notifications` antes de testar outro servidor. Para testes de notificações fora da sessão, use um barramento próprio com `dbus-run-session` e diretórios XDG temporários. Uma execução QML offscreen ajuda a achar erros de importação e de objetos raiz. Janelas layer-shell, bandeja e workspaces precisam de teste no compositor apropriado.

## Layout e componentes

- Localize o componente e a configuração que decide em quais monitores e seções da barra ele aparece. Mantenha o relógio alinhado ao centro quando ajustar os grupos laterais. Teste outra resolução e a configuração com o widget desligado.
- Use as APIs nativas do Quickshell para Hyprland, PipeWire, MPRIS, Bluetooth, bandeja ou notificações quando a versão as oferecer. Assim, o widget reage a mudanças mesmo quando elas vêm de outro aplicativo. Preserve a falta de dispositivo ou de serviço como um estado visível e trate a troca de saída de áudio e de monitor.
- Em `Text` que recebe títulos de janela, notificações, saída de comandos ou nomes de rede, defina `textFormat: Text.PlainText`. Passe argumentos separados a processos para que esses valores sejam tratados como dados. Preserve limites de texto e de entradas para histórico ou dados externos.
- Reutilize as cores, o espaçamento e a preferência de movimento da configuração. Use `qsTr` em rótulos do widget e `Qt.locale()` para datas e números. Confira a largura depois de traduzir rótulos ou trocar fontes.

## Teste de comportamento

Valide os logs após o carregamento e reproduza a ação real. Para notificações no barramento da sessão escolhida, use `notify-send "Teste da barra" "Mensagem de validação"` e confira a entrega, o histórico, o DND e as ações interativas quando alteradas. Para widgets que chamam serviços, teste também o dispositivo desconectado ou o serviço indisponível.

## Leitores de consumo de agentes

Se a sessão tiver `dotfiles-agent-usage`, inclua o novo leitor em `${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/agent-usage.json`. A lista substitui o padrão. Mantenha a entrada do Codex para continuar lendo seus registros.

```json
[
  {"name": "Codex", "command": ["~/.local/bin/dotfiles-codex-usage"]},
  {"name": "Outro agente", "command": ["~/.local/bin/meu-leitor-de-uso"]}
]
```

Cada comando deve imprimir um objeto JSON em stdout. `sessionTokens` é o total registrado da última sessão e pode ser `null`. `windows` inclui o percentual consumido, duração em minutos e horário de renovação em segundos Unix. `limitsUpdated` é a hora Unix do registro de limites e pode ser `null`. Omita métricas que o agente não fornece. Leia registros de uso ou uma interface suportada e preserve credenciais e conteúdo da sessão fora da saída do leitor.

```json
{"sessionTokens": 12345, "windows": [], "limitsUpdated": null}
```

Execute `dotfiles-agent-usage` para conferir os dados de todos os leitores. O teste deve incluir leitor ausente, registros sem métricas e janela expirada. Os comandos rodam diretamente, com limite de três segundos por leitor. O painel usa as métricas disponíveis e a barra mostra o primeiro leitor com dados.
