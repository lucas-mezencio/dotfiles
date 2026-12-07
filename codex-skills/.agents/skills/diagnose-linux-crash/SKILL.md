---
name: diagnose-linux-crash
description: >-
  Diagnostique encerramentos inesperados de processos Linux com systemd-coredump,
  journal e GDB. Use para SIGSEGV, SIGABRT, falhas após atualizações, notificações
  de crash, ausência de um core esperado ou backtraces que precisam de símbolos.
license: MIT
---

# Diagnóstico de crash no Linux

## Identifique o evento

Use o nome ou caminho do executável, o horário e, quando existir, o PID. No caso de script, o campo `EXE` pode apontar para o interpretador. Comece pelo usuário atual se a falha for de um aplicativo da sessão.

```bash
coredumpctl --no-pager --since "$since" list "COREDUMP_UID=$(id -u)"
coredumpctl --no-pager --since "$since" --until "$until" -1 info \
  "COREDUMP_PID=$pid" "COREDUMP_EXE=$exe"
```

Use uma janela estreita com `since` e `until` para distinguir PIDs reutilizados. Compare sinal, data, linha de comando, unidade ou cgroup e disponibilidade do core. Procure eventos repetidos e falhas de outros processos no mesmo intervalo.

## Correlacione a linha do tempo

```bash
journalctl --no-pager --since "$since" --until "$until"
journalctl -k --no-pager --since "$since" --until "$until"
free -h
```

- Filtre pelo boot do evento, pela unidade ou pelo PID quando o volume for alto. Para um serviço de usuário, consulte também `journalctl --user -u "$unit"`. Procure OOM, reset da GPU, I/O e avisos do mesmo aplicativo antes da queda. A memória medida agora serve apenas para contexto.
- Em Arch e derivados, cruze o horário com `/var/log/pacman.log` e a versão instalada (`pacman -Q`). Procure alterações nos arquivos estritamente relacionados à operação, por exemplo uma imagem que o aplicativo tentava abrir. Atualizações e horários coincidentes são indícios. Confira se existe uma reprodução ou uma pilha que os associe à falha.
- Se houver registro, mas o core estiver `missing`, `none`, `error` ou `truncated`, relate essa condição. Confira, conforme o caso, a retenção do systemd-coredump, a permissão de leitura e `LimitCORE` da unidade. Para uma queda sem registro, confira o journal, `kernel.core_pattern` e a política de core da sessão ou unidade que iniciou o processo. [systemd-coredump](https://www.freedesktop.org/software/systemd/man/latest/systemd-coredump.html)

## Leia as pilhas e simbolize

Com um core acessível e GDB instalados, use `coredumpctl debug` em lote, que gerencia o arquivo temporário. Busque as pilhas das threads sem imprimir os valores das variáveis locais por padrão.

```bash
coredumpctl --since "$since" --until "$until" \
  --debugger-arguments='-nx -batch -iex "set auto-load off" -iex "set debuginfod enabled off" -ex "thread apply all bt"' \
  debug "COREDUMP_PID=$pid" "COREDUMP_EXE=$exe"
```

Compare os build IDs dos binários e bibliotecas. Se o executável já foi atualizado, procure a versão correspondente no cache local ou os símbolos do fornecedor. Para pacotes do Arch com símbolos publicados, o GDB pode buscar símbolos por build ID. Quando a consulta externa couber no diagnóstico, defina `DEBUGINFOD_URLS=https://debuginfod.archlinux.org` para o comando e troque `set debuginfod enabled off` por `set debuginfod enabled on` nos argumentos. [Debuginfod no GDB](https://sourceware.org/gdb/current/onlinedocs/gdb.html/Debuginfod-Settings.html)

Observe também o trabalho nas outras threads, por exemplo decodificação, I/O, filas da GPU ou extensões. Registre quais frames ficaram sem símbolos e qual evidência sustenta a ligação com um módulo. Core dumps, argumentos e logs podem conter dados pessoais. Resuma apenas o necessário e preserve o acesso restrito a qualquer extração temporária.

## Informe o resultado

Registre a ação que antecedeu a queda, o processo e o sinal, as versões relevantes e a conclusão sustentada pelas evidências. Indique hipóteses em aberto e como distingui-las. Se houver risco de perda de trabalho, procure a recuperação específica do aplicativo. Para um mantenedor, prepare passos de reprodução e um backtrace reduzido quando o usuário pedir.
