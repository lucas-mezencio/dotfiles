# Projeto Qt Quick pequeno com qmake6

No Arch, use `base-devel`, `qt6-base` e `qt6-declarative`. Instale `qt6-wayland` para rodar nativamente em Wayland. Outros módulos, como `qt6-multimedia`, `qt6-svg` e `qt6-tools`, entram conforme os recursos usados.

O exemplo usa `org.example.Counter` para demonstrar um ID de desktop. Escolha o ID do projeto antes de distribuir o aplicativo.

## counter.pro

```qmake
TEMPLATE = app
TARGET = counter
CONFIG += c++17
QT += quick quickcontrols2
SOURCES += main.cpp
HEADERS += counter.h
RESOURCES += resources.qrc
```

## counter.h

```cpp
#pragma once

#include <QObject>

class Counter : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int value READ value NOTIFY valueChanged FINAL)

public:
    int value() const { return m_value; }

    Q_INVOKABLE void increment()
    {
        ++m_value;
        emit valueChanged();
    }

signals:
    void valueChanged();

private:
    int m_value = 0;
};
```

## main.cpp

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QVariant>

#include "counter.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setDesktopFileName(QStringLiteral("org.example.Counter"));

    Counter counter;
    QQmlApplicationEngine engine;
    engine.setInitialProperties({{QStringLiteral("backend"), QVariant::fromValue(&counter)}});
    engine.load(QUrl(QStringLiteral("qrc:/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;

    return app.exec();
}
```

## Main.qml

```qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window
    required property QtObject backend

    width: 280
    height: 140
    title: qsTr("Counter")
    visible: true

    ColumnLayout {
        anchors.centerIn: parent

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: window.backend.value.toLocaleString(Qt.locale(), "f", 0)
        }

        Button {
            Layout.alignment: Qt.AlignHCenter
            focus: true
            text: qsTr("Increment")
            onClicked: window.backend.increment()
        }
    }
}
```

A propriedade está declarada como `QtObject` neste exemplo curto. Num app com mais componentes, registre o backend como tipo QML para que as ferramentas possam checar seus membros.

## resources.qrc

```xml
<RCC>
    <qresource prefix="/">
        <file>Main.qml</file>
    </qresource>
</RCC>
```

## Validação

```bash
mkdir -p build
(
  cd build || exit
  qmake6 ../counter.pro && make
)
QT_QPA_PLATFORMTHEME= QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software ./build/counter
```

Para testar a ação sem uma tela, carregue o mesmo QML num teste Qt, envie o clique ou a tecla ao botão e verifique a mudança em `Counter::value()`. Para um preview visual, capture a janela carregada pelo teste com `QQuickWindow::grabWindow()`. Use conteúdo fictício e compare escala, contraste e interação em uma sessão Wayland quando isso fizer parte da entrega.
