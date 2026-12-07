# Adaptação de utilitários ao desktop

## Identifique o que o usuário quer preservar

Abra a implementação e a documentação da versão instalada, quando disponíveis. Identifique como o usuário chega ao recurso, quais ações são importantes e onde o app lê e grava dados. Uma captura com dados fictícios ajuda a comparar densidade, foco e feedback visual em diferentes escalas. Em Arch, `pacman -Qo` identifica o pacote do binário ou lançador. Aplique mudanças no projeto que o usuário mantém ou num módulo seu de dotfiles.

## Use o ponto de integração existente

| Evidência na instalação | Adaptação |
|---|---|
| O app expõe configuração de tema, ícones ou estilo e cobre as ações pedidas | Ajuste o mecanismo suportado pelo app. Confirme a origem da paleta, a precedência diante da configuração pessoal e o comportamento depois de reiniciar. |
| O app tem CLI estruturada, API ou D-Bus que cobre o fluxo | Faça uma interface fina sobre essa entrada. Passe argumentos separados, valide a resposta, mapeie falhas e mantenha a configuração do app compatível. |
| A ação é específica da sessão, com interação curta a partir da barra | Integre ao shell ativo. No Quickshell, use os componentes e a paleta existentes. Deixe ações em helpers verificáveis quando precisarem rodar também fora da interface. |
| O app precisa de janela independente ou a API existente não cobre o fluxo autorizado | Preserve código de domínio reutilizável. Modele em C++/Qt a menor parte necessária e use QML para apresentação. Avalie o custo de manter dependências e formatos antes de substituir o backend. |

Num ajuste de monitores, leia as saídas, modos, escalas e transformações pelo compositor. Mostre as dimensões no espaço lógico e use o mecanismo de aplicação do compositor. Preserve as opções dos demais monitores. Para alterações que podem tirar a tela de uso, ofereça aplicação temporária com confirmação e retorno à configuração anterior. Valide dados e conectores de fixtures fora da sessão ativa. Só trate persistência como pronta depois de verificar o estado após recarregar a configuração.

## Confira a integração

- Herde as cores, fonte e ícones dos componentes já usados pelo desktop. Veja contraste, escala, foco por teclado, estados indisponíveis e mensagens de erro com a paleta escolhida. Preserve a possibilidade de rodar o app com seu tema padrão quando o tema local estiver ausente.
- Valide o backend com entradas representativas, incluindo erros e ausência de dispositivos ou ferramentas. Rode a mesma operação na aplicação e, se houver, pela CLI. Use Qt offscreen para carregamento, layout e ações que puder simular. Use Wayland para validar foco, portal e associação da janela com o launcher quando fizerem parte da entrega.
- Para arquivos do usuário, identifique o arquivo que é a fonte de verdade. Grave configurações atomicamente e mantenha controle de edição com o usuário. Registre de onde vem cada nova dependência e quando a execução ainda precisa do desktop original.
