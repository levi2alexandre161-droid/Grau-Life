# Estrada Life

Primeiro protótipo em Godot 4.7.2, GDScript e renderização Compatibility. Abra project.godot e pressione F5.

Leve café ao armazém a 180 m. Use W para acelerar, A e D para dirigir e S para frear. No celular em modo horizontal, use os botões na tela. Pare com o centro do caminhão na área verde. R ou Reiniciar repete a entrega. Passar da zona de entrega reinicia o trajeto.

O protótipo usa movimento simplificado, câmera externa e um corredor de direção limitado. Não há marcha a ré, colisão física com o cenário ou economia nesta etapa.

Para gerar a versão Web com os modelos de exportação instalados, execute na raiz do projeto

```sh
mkdir -p dist/web
godot --headless --export-release Web dist/web/index.html
python3 -m http.server 8080 --directory dist/web
```

Abra http://localhost:8080 no navegador.
