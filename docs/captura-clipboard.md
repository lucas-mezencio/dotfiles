# Captura e área de transferência

No menu Quickshell da sessão independente, abra **Ações → Captura**. Os mesmos comandos funcionam no terminal.

| Comando | Ação |
|---|---|
| `dotfiles-desktop screenshot smart` | Congela o monitor em foco. Arraste para selecionar uma área, clique dentro de uma janela para recortar sua área ou clique no fundo para capturar o monitor. Escape cancela. |
| `dotfiles-desktop screenshot region` | Seleciona uma área com Slurp, inclusive entre monitores. |
| `dotfiles-desktop screenshot windows` | Seleciona o retângulo de uma janela visível. |
| `dotfiles-desktop screenshot active` | Captura o retângulo da janela em foco. |
| `dotfiles-desktop screenshot monitor` | Captura o monitor em foco imediatamente. |
| `dotfiles-desktop screenshot fullscreen` | Captura todas as telas imediatamente. |
| `dotfiles-desktop screenshot scroll` | Inicia captura vertical por rolagem manual ou finaliza a captura em andamento. |
| `dotfiles-desktop screenshot text` | Seleciona uma região e copia o texto por OCR local. |
| `dotfiles-desktop screenshot qr` | Seleciona uma região e copia o conteúdo de um QR code. |
| `dotfiles-desktop record` | Inicia ou para uma gravação da fonte escolhida no portal, com áudio da saída padrão. |

Por padrão, as capturas em PNG vão tanto para a área de transferência quanto para `Pictures/Screenshots` em seu diretório de imagens XDG. Acrescente `copy` para só copiar, `save` para só salvar ou `edit` para abrir o Satty. As notificações de capturas salvas oferecem **Abrir** e, com Satty instalado, **Editar**. [Grim e Slurp](https://wiki.hypr.land/0.57.0/useful-utilities/screenshots-and-recording/) · [Satty](https://github.com/Satty-org/Satty)

Na captura interativa, o Quickshell exibe uma imagem tirada antes de abrir o seletor. Os recortes usam os pixels desse quadro, inclusive com escala fracionária. As janelas são recortadas pela posição visível, incluindo qualquer coisa que já esteja por cima. Sem o Quickshell disponível, Slurp oferece a seleção ao vivo.

Para a captura com rolagem, selecione só o conteúdo que rola e role para baixo em passos pequenos. Execute a mesma ação novamente para finalizar. O programa junta quadros que tiverem sobreposição verificável e para ao atingir o limite de tamanho ou após 90 segundos. Cabeçalhos fixos, regiões animadas e rolagem muito rápida podem impedir o encaixe. As imagens intermediárias ficam no runtime da sessão e não entram no histórico de capturas.

A gravação usa GPU Screen Recorder com o seletor do portal, salva em `Videos/Screencasts` e inclui o áudio do desktop. Se quiser selecionar microfone, webcam ou outras opções de codificação, use a interface do próprio gravador. [GPU Screen Recorder](https://git.dec05eba.com/gpu-screen-recorder/about/)

Para o fluxo inteiro, instale `grim`, `slurp`, `imagemagick`, `python`, `wl-clipboard`, `xdg-user-dirs`, `xdg-utils`, `file`, `libnotify` e `cliphist` no Arch. As opções de anotação, OCR e QR aparecem se houver `satty`, `tesseract` ou `zbar`, respectivamente. Para OCR inglês, instale `tesseract-data-eng`. Para inglês e português, instale também `tesseract-data-por` e defina `DOTFILES_OCR_LANG=eng+por` no ambiente da sessão. [Pacote Cliphist](https://archlinux.org/packages/extra/x86_64/cliphist/) · [Idiomas Tesseract](https://tesseract-ocr.github.io/tessdoc/Data-Files-in-different-versions.html)

## Clipboard

`Super+Ctrl+V` e `dotfiles-desktop clipboard` abrem o mesmo histórico. Digite parte da prévia para buscar e use as setas para mudar de item. Enter repõe o item selecionado na área de transferência, e `Ctrl+Delete` o exclui do histórico. Os botões **Copiar** e **×** fazem a mesma coisa pelo mouse. **Limpar histórico** pede confirmação. Ao copiar, use o atalho de colar do aplicativo na janela anterior.

A galeria lê o banco do Cliphist e gera miniaturas de imagens ao exibi-las. O tipo MIME é inferido do conteúdo na hora de copiar. Sem o Quickshell, o atalho usa o seletor de texto do Fuzzel. [Cliphist](https://github.com/sentriz/cliphist) · [wl-clipboard](https://github.com/bugaevc/wl-clipboard)
