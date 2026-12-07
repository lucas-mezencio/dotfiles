# Lançador e empacotamento Arch

## Entrada de desktop

Use um ID coerente com o código e um nome de executável instalado no PATH. Por exemplo, `org.example.Counter.desktop` acompanha `setDesktopFileName("org.example.Counter")` e o executável `counter`.

```ini
[Desktop Entry]
Type=Application
Name=Counter
Name[pt_BR]=Contador
Exec=counter
Icon=org.example.Counter
Terminal=false
Categories=Utility;
```

Valide com `desktop-file-validate org.example.Counter.desktop`. Declare `%f` ou outros códigos de campo e os MIME types somente quando a interface da linha de comando suportar a ação correspondente. [Desktop Entry Specification](https://specifications.freedesktop.org/desktop-entry/latest/)

## PKGBUILD

Declare as dependências em tempo de execução, incluindo módulos Qt e ferramentas realmente usadas. Restrinja `makedepends` ao que só o build precisa. Use fontes versionadas e checksums. No `build()`, rode o mesmo build usado no desenvolvimento, partindo do diretório extraído em `$srcdir`. Use `check()` para testes existentes.

Em `package()`, instale sob `$pkgdir`. Neste exemplo, `$srcdir/$pkgname-$pkgver` é a raiz do tarball, e `build/counter` é o resultado do qmake. Instale também o aviso de licença do projeto quando a licença exigir.

```bash
package() {
  cd "$srcdir/$pkgname-$pkgver"
  install -Dm755 build/counter "$pkgdir/usr/bin/counter"
  install -Dm644 org.example.Counter.desktop \
    "$pkgdir/usr/share/applications/org.example.Counter.desktop"
  install -Dm644 org.example.Counter.svg \
    "$pkgdir/usr/share/icons/hicolor/scalable/apps/org.example.Counter.svg"
}
```

Rode `makepkg` como usuário comum e confira o conteúdo com `pacman -Qlp <arquivo.pkg.tar.zst>`. Use `makepkg --printsrcinfo` se for preparar o pacote para o AUR. A instalação local é uma etapa própria, com `pacman -U`, quando solicitada. [Manual do PKGBUILD](https://man.archlinux.org/man/PKGBUILD.5.en) · [Manual do makepkg](https://man.archlinux.org/man/makepkg.8.en)
