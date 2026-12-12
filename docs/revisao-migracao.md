# Perguntas para revisar a migração

As preferências do desktop atual são a referência para a instalação nova do Arch. Use esta lista depois de testar a sessão para decidir o que vale ajustar. [Plano de migração](migracao-arch-cachyos.md)

## Decisões da primeira instalação

- **Base.** Arch puro com um kernel `linux`, Limine em Tokyo Night, Windows na ESP separada com entrada manual, Btrfs sobre LUKS e hibernação em swapfile criptografado. A política inicial mantém um snapshot da raiz e um da home. O menu de snapshots do Limine tem um caminho de integração opcional. [Configuração da base](base-arch-cachyos.md)
- **Desktop.** Manter os atalhos pessoais, a ordem da barra, workspaces por monitor, relógio mundial, previsão, lembretes e emojis pelo atalho. Os atalhos novos compartilhados entram em `bindings-local.lua`. O dock e o indicador de atualizações ficam desativados. O layout da barra é editado em QML. [Configuração da sessão](desktop-hyprland.md)
- **Painéis.** Levar captura, clipboard, layout e brilho dos monitores, mixer e seletor de áudio, Wi-Fi e Bluetooth com pareamento, e modos rápidos. Manter a base de notificações. [Painéis da sessão](desktop-hyprland.md#configuração-da-barra-e-dos-painéis)
- **Aparência.** Uma paleta embutida, Tokyo Night. A aplicação alcança terminal, compositor, Quickshell e adaptadores GTK/Qt. O desenho da tela de lock e do login será decidido depois de testar a sessão nova. [Temas](tema-e-mise.md)
- **Aplicativos.** Ghostty, Chromium e Nautilus como escolhas de referência. GNOME Papers, imv, mpv e Neovim para os tipos indicados no guia de apps. Yazi continua disponível sob demanda. Python e Node vêm do pacman. Steam usa o perfil AMD de 32 bits. [Manifestos e associações](apps-arch.md)
- **Skills.** Usar os nomes portáveis do módulo existente para migração, desktop, diagnóstico e apps Qt. [Skills](skills-codex.md)

As perguntas abaixo são o registro anterior à decisão. Use o [guia da instalação](migracao-arch-cachyos.md) para seguir a seleção acima.

## Preferências registradas em dezembro de 2026

- Arch puro com Limine e a entrada do Windows. Preservar a aparência da tela de login com uma marca própria.
- Hyprland e Quickshell com as preferências pessoais no repositório. A barra, os widgets e a captura fazem parte do fluxo principal. Os atalhos pessoais e overrides têm prioridade sobre os padrões do perfil.
- Chromium e os básicos no manifesto inicial. Manter o export de pacotes como referência e criar web apps, ajustar associações e instalar aplicativos de trabalho sob demanda.
- Manter mise disponível onde faz diferença, com o Go do Arch como caminho inicial. Usar as skills locais para portar os próximos recursos, diagnosticar falhas e adaptar utilitários.

O [roteiro atualizado](migracao-arch-cachyos.md#por-onde-começar) é o ponto de partida. Os itens abaixo ajudam a comparar a sessão nova com a anterior depois que o fluxo principal estiver testado.

## Conveniências avaliadas antes desta rodada

Este inventário registra o ponto de partida e as opções que foram avaliadas. O comportamento entregue nesta rodada está no [guia da sessão](desktop-hyprland.md).

| Opção | Já existe nos dotfiles | O que pode entrar |
|---|---|---|
| 1. Notificações | Toasts agrupados por app, imagens, ações, histórico de 100 itens e Não Perturbe persistente. | Silenciar toasts em tela cheia sem perder o histórico, pausar a expiração ao passar o mouse e dar acesso à ação da última notificação por teclado. [Notificações no Omarchy 4.6](https://github.com/omacom/omarchy/blob/v4.6.0/docs/notifications.md) |
| 2. Captura | Região e desktop inteiro, salvar, copiar e gravar pelo portal. | Escolher janela ou monitor com um clique, congelar a imagem durante a seleção e abrir a captura para anotar ou ocultar dados. OCR e captura com rolagem podem ser opções separadas. [Captura no Omarchy](https://omarchy.org/manual/screenshots-recording/) |
| 3. Clipboard | Histórico pelo Cliphist com seletor Fuzzel. | Galeria pesquisável com miniaturas de imagem, excluir um item e limpar o histórico pelo painel. [Clipboard no Omarchy](https://omarchy.org/manual/hotkeys/#universal-clipboard) |
| 4. Monitores | Mapa clicável, setas de posicionamento e controle de brilho DDC quando configurado. | Arrastar telas, ajustar escala e frequência no painel e lembrar o monitor físico ao trocar o cabo de porta. [Painel de monitores](https://omarchy.org/manual/monitors/) |
| 5. Áudio | Volume, mudo, escolha de entrada/saída e atalho para o `pavucontrol`. | Mixer por aplicativo e indicador clicável de microfone em uso. [Controles da barra](https://omarchy.org/manual/the-top-bar/) |
| 6. Modos rápidos | Luz noturna, Não Perturbe e visibilidade da barra. | **Manter acordado** durante apresentações e modo foco para reduzir distrações, com um indicador enquanto estiverem ativos. [Modos e inatividade](https://omarchy.org/manual/toggles-idle-screensaver/) |
| 7. Dock | Opcional, com atalhos de apps fixados e ocultação em tela cheia. | Mostrar apps em execução, focar suas janelas com um clique e revelar o dock ao encostar o mouse na borda. [Dock](https://omarchy.org/manual/navigation/) |
| 8. Barra configurável | Layout editável no QML e bandeja de apps. | Arrastar widgets, fixar ícones importantes e recolher o resto da bandeja. [Barra e widgets](https://omarchy.org/manual/the-top-bar/) |
| 9. Rede e Bluetooth | Estado e ações básicas nos painéis, com gerenciamento completo em utilitários externos. | Selecionar Wi-Fi e parear dispositivos diretamente nos painéis. [Controles da barra](https://omarchy.org/manual/the-top-bar/) |
| 10. Aparência e descanso | Paleta do desktop, tela de bloqueio e bloqueio por inatividade. | Conjuntos de ícones opcionais, prévia de wallpaper e animação de descanso antes do lock. [Temas e ícones](https://omarchy.org/manual/themes/) · [Protetor de tela](https://omarchy.org/manual/toggles-idle-screensaver/) |

## Base e boot

- **Distro e kernel.** Arch com o kernel `linux` ou CachyOS com o kernel e a detecção de hardware da distro? Vale instalar um segundo kernel, além do initramfs de recuperação?
- **Limine.** Por enquanto a paleta é Tokyo Night. Quando mexermos no visual, qual nome e tempo de espera queremos? O Windows deve aparecer no menu do Limine ou continuar acessível pelo menu UEFI da placa-mãe?
- **Disco.** A referência é Btrfs sobre LUKS2 com senha. Queremos medir o custo de I/O na máquina ou manter o padrão atual? Vale manter zram, hibernação e snapshots no menu?

## Hyprland e Quickshell

- **Sessão.** Os atalhos, o comportamento do scratchpad, o layout das duas telas e os pop-ups da Steam batem com o que você usa hoje? Qual tecla deve abrir o histórico de notificações, se quiser uma além do botão na barra?
- **Barra.** Quer a mesma ordem de widgets nas duas telas? Vale manter relógio mundial, atualizações e previsão configurável no layout? Quer ativar dock, lembretes ou o seletor de emojis? [Layout e recursos opcionais](desktop-hyprland.md#quickshell)
- **Painéis.** Os utilitários de rede, Bluetooth e monitores abertos pela barra são suficientes? Vale trazer pareamento, edição da rede e configuração de saídas para os próprios painéis?
- **Notificações.** Até quantas entradas guardar? Quanto tempo deixar os avisos visíveis? Faz sentido silenciar avisos durante gravações ou exibição em tela cheia?
- **Brilho e captura.** Qual saída realmente responde a DDC? Vale habilitar o controle de brilho pelo shell nessa saída? O seletor oficial do portal é suficiente para o compartilhamento de tela?

## Skills, tema e runtimes

- **Skills.** Quais guias são usados com frequência e merecem exemplos específicos deste desktop? Depois de testar as três, vale substituir os atalhos de skill antigos pelos nomes portáveis?
- **Tema.** Manter JetBrainsMono Nerd Font, Adwaita a 24 px e o papel de parede atual? A imagem está no módulo local e precisa ser restaurada em um clone novo. Quais outros componentes deveriam seguir a paleta? [Restauração do wallpaper](tema-e-mise.md#papel-de-parede)
- **Runtimes.** O padrão inicial é Go e Java do `pacman`, com `mise` opcional por projeto. Quais projetos precisam fixar versões? Há outros runtimes que devem entrar na instalação inicial?

## Apps

GNOME Calculator e zoxide estão confirmados. Yazi e KiCad ficam para instalação manual. O Yazi pode ser aplicado com seu módulo quando for usado como explorador no terminal.

- **Terminal, navegador e arquivos.** O desktop atual usa Ghostty, Chromium e Nautilus. Quais serão os padrões numa instalação nova?
- **Visualizadores e mídia.** Hoje PDF abre no Evince, imagens no imv e áudio e vídeo no mpv. Quer manter essas associações ou escolher outras?
- **Trabalho e jogos.** Quais apps entram na lista inicial? Steam e os drivers AMD de 32 bits podem ser instalados juntos quando forem necessários.

## Validação na máquina

- Iniciar pelo Limine, desbloquear a raiz por senha, testar a entrada de recuperação e repetir o boot após atualizar o kernel e o bootloader.
- Conferir OpenGL e Vulkan na Radeon, rede cabeada e Wi-Fi, Bluetooth, áudio analógico e áudio via HDMI/DP.
- Na sessão independente, testar os dois monitores, bloqueio, suspensão, retorno, captura, gravação, compartilhamento de tela e troca de saída de áudio.
- Disparar notificações com ações, conferir agrupamento e Não Perturbe, reiniciar o Quickshell e abrir o histórico. Desligar um widget e verificar os demais.
