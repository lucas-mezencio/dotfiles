---
name: build-qt-quick-app
description: >-
  Crie, mantenha ou adapte um utilitário gráfico ao desktop Linux. Use para
  integrar um app existente ao tema e à sessão ou construir uma interface
  Qt Quick com backend Qt, validar em Wayland e empacotar para Arch.
license: MIT
---

# Aplicativo desktop com C++ e Qt Quick

Use o diretório e o sistema de build do projeto. Para um aplicativo pequeno começando do zero, o [projeto de referência com qmake6](references/starter.md) tem janela, backend e recursos incorporados ao binário. Se o projeto usa CMake, preserve `qt_add_qml_module` e a forma de carregar QML que ele já adota. [qmake](https://doc.qt.io/qt-6/qmake-project-files.html) · [Módulos QML no CMake](https://doc.qt.io/qt-6/qt-add-qml-module.html)

Para integrar ou substituir a interface de um aplicativo instalado, leia [Adaptação de utilitários ao desktop](references/adapt-desktop-app.md). Esse fluxo ajuda a escolher entre ajustar o app, reaproveitar seu backend e criar uma interface Qt Quick ou Quickshell sobre uma API pública.

## Comportamento e interface

- Modele estado, I/O e subprocessos no C++ e exponha propriedades com sinais `NOTIFY` e ações com `Q_INVOKABLE`. A interface QML trata layout, interação e foco. Prefira propriedades tipadas e passe argumentos separados ao usar `QProcess`. Deixe mídia pesada fora da thread da interface e apresente erros no ponto onde o usuário pode resolvê-los.
- Use a paleta e o estilo do Qt como base. Se houver integração com um tema local, configure-a como opcional e confira troca de arquivo ou link, contraste e comportamento sem o tema. Em Linux, use o diálogo de arquivo do Qt e valide a integração no desktop alvo quando o seletor via portal for um requisito.
- Defina foco inicial, acesso por teclado e feedback para as ações do app. Em campos de edição, preserve os atalhos esperados para texto, teclado e tecnologias assistivas. `qsTr` e `tr` preservam a possibilidade de tradução. Para números, datas e plurais, use a API de locale e os formatos do Qt.
- Use `QSaveFile` para salvar atomicamente quando substituir um arquivo. Para importação ou exportação, confirme as saídas e preserve o original conforme o fluxo pedido. Se o app precisar de automação, exponha os comandos relevantes em modo sem display e mantenha os erros no stderr.

## Compile, teste e integre ao desktop

Compile fora da árvore de fontes. Teste o backend com Qt Test e diretórios temporários quando houver manipulação de arquivos. Rode a janela offscreen para verificar o carregamento e a interação que puder ser simulada. Teste com Wayland para foco, portal e identidade de janela.

Se a entrega incluir lançamento pelo menu ou empacotamento, mantenha coerentes o binário apontado por `Exec`, o ID do arquivo `.desktop`, `QGuiApplication::setDesktopFileName` e o nome do ícone. Declare as entradas que o app suporta. Para empacotar, [prepare e confira o pacote Arch](references/arch-package.md).
