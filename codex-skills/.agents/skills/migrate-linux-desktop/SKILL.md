---
name: migrate-linux-desktop
description: >-
  Extraia comportamentos de um desktop Linux em uso, como Omarchy, e porte
  para dotfiles independentes de Arch. Use para recuperar um inventário,
  continuar uma migração, encontrar dependências da distro e preservar
  recursos do desktop em módulos instaláveis e verificáveis.
---

# Migração incremental de desktop Linux

## Retome o trabalho existente

- Abra as instruções do repositório, o status do Git e os guias ou inventários já escritos. Se houver trabalho anterior acessível, recupere as decisões feitas lá. Anotações antigas orientam a busca. Confira na sessão atual o que pode ter mudado com uma atualização.
- Comece pelos comportamentos que o usuário já chamou de úteis. Use a configuração efetiva para identificar recursos implícitos, como ações da barra, portal de captura, padrões XDG e atalhos ativos. Trate presença de um pacote como evidência de disponibilidade. Use o uso observado e as preferências declaradas para definir a lista inicial.
- Em uma base com GNU Stow, encontre os módulos e resolva symlinks antes de editar. Para cada comportamento escolhido, registre a origem, a entrada usada na sessão, o artefato novo, as dependências e o teste que demonstra a equivalência. Atualize o registro existente. Use o inventário longo para investigar lacunas à medida que elas afetam o uso.

## Inspecione os pontos de entrada reais

- **Sessão.** Consulte o alvo de `display-manager.service`, as entradas em `/usr/share/wayland-sessions`, os serviços ativos de usuário, os processos do compositor e de Quickshell e a cadeia de imports da configuração efetiva. Confirme nomes e argumentos das unidades, configuração de entrada, ordem de overrides e versão dos componentes.
- **Desktop.** Use consultas de leitura como `hyprctl -j binds`, `hyprctl -j monitors all`, `qs list` e `systemctl --user cat` conforme o componente. Para cada ação que vale preservar, siga o atalho ou widget até o CLI, portal, serviço ou API responsável. Valide os scripts transitivos, o ambiente e os caminhos de estado que eles esperam.
- **Aplicativos e base.** Prefira o exportador de pacotes já presente no repositório quando houver. No Arch, `pacman -Qe` identifica instalações explícitas e `pacman -Qm` mostra pacotes ausentes dos bancos configurados, incluindo possíveis builds locais e AUR. Compare com os repositórios do destino, já que um nome pode existir no Arch e ser fornecido pela distro de origem na máquina atual. Inspecione pacotes com `pacman -Qo`, defaults com `xdg-mime query default` e interfaces ativas com os utilitários dos componentes. Mantenha a fotografia dos pacotes disponível para filtragem e a seleção de instalação inicial editável.
- **Boot e login.** Identifique firmware, partições EFI, sistema de arquivos e display manager efetivo. Guarde modelos de sistema separados do Stow de usuário e parametrizados para o host de destino. Deixe os mecanismos de autenticação com o gerenciador de login e PAM. Faça inspeções focadas, sem copiar perfis de navegador, credenciais ou logs de uso para o repositório.

## Entregue por comportamento

- Porte um fluxo identificável de cada vez, incluindo sua entrada normal. Aponte widgets e atalhos para comandos ou serviços mantidos pelo repositório. Prefira protocolos e pacotes do destino para manter o fluxo normal de atualização. Ao adaptar código da distro, preserve a atribuição e verifique a licença dos assets usados.
- Guarde preferências pessoais em arquivos pertencentes ao usuário e mantenha uma ordem clara de overrides. Com utilitários que salvam preferências, separe o estado editável das definições versionadas. Quando o usuário cria web apps sob demanda, versionar o criador permite escolher os lançadores depois de aplicar o Stow.
- Valide o módulo no destino com um dry-run do Stow e uma árvore temporária quando pertinente. Use a validação do compositor e do QML, e execute CLI ou integração com dados de teste. Teste com os pacotes do destino num ambiente que não precise dos arquivos nem dos comandos da distro de origem. Registre o alcance de cada verificação e os testes que ainda exigem hardware.
- Comece a implementação pelos recursos autorizados e reversíveis. Use configurações alternativas ou um usuário/ambiente de teste para boot, login, sessão e alterações de hardware enquanto estiver preparando a migração. Pergunte apenas quando uma decisão afeta a entrega e ainda depende de preferência, autorização ou informação do usuário.
