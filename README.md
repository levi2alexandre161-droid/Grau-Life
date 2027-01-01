# Estrada Life

Primeiro protótipo em Godot 4.7.2, GDScript e renderização Compatibility. Abra project.godot e pressione F5.

Leve café ao armazém a 180 m. Use W para acelerar, A e D para dirigir e S para frear. No celular em modo horizontal, use os botões na tela. Pare com o centro do caminhão na área verde. R ou Reiniciar repete a entrega. Se passar da entrega, faça a volta ou reinicie.

O protótipo usa movimento simplificado, câmera externa e direção livre no plano horizontal. Não há marcha a ré, colisão física com o cenário ou economia nesta etapa.

## Editar o mapa pelo celular

1. Extraia o ZIP em uma pasta nova. Importe project.godot no Godot 4.7.2 e abra estrada/rodovia.tscn na aba 3D. Use a árvore Cena para selecionar objetos pequenos. Se o objeto estiver longe, use a opção de focar a seleção no menu da vista 3D.
2. Para experimentar, expanda Vegetacao e selecione Arvore0. No Inspetor, abra Transform e mude Position X de −14 para −11. Salve e pressione ▶ para conferir. Para fazer outra árvore, duplique o nó e mude X ou Z.
3. Em Estradas, duplique Trecho09 e defina a posição do novo trecho como (0, 0, −320). Cada reta mede 40 m de comprimento por 14 m de largura. O encaixe é de centro a centro. Também é possível girar as peças em Y ou mudar a escala local Z para ajustar o comprimento.
4. A posição e a rotação Y de Caminhao definem a partida. Entrega é a área verde. Mova Galpao separadamente para junto dela. Mantenha os nomes Caminhao e Entrega e deixe ambos diretamente sob Rodovia. Use Y = 0 para as peças no chão. O caminhão aponta para −Z quando a rotação é zero.
5. Para adicionar objetos, selecione Rodovia ou um grupo e use Instanciar cena filha. Escolha uma cena em pecas/, como placa.tscn ou arvore.tscn. Mover uma instância altera só aquela peça. Editar a cena original em pecas/ muda todas as cópias. Preserve os nós Eixo do caminhão para as rodas girarem.
6. Antes de atualizar, guarde uma cópia da pasta inteira. O mapa fica em estrada/rodovia.tscn e depende dos arquivos de pecas/. As alterações locais não são sincronizadas automaticamente.

O caminhão reduz a velocidade fora das retas. O cenário é decorativo e a condução não acompanha rampas. Teste automatizado no computador com `godot --headless --fixed-fps 60 --script tests/mapa.gd`.

Para gerar a versão Web com os modelos de exportação instalados, execute na raiz do projeto

```sh
mkdir -p dist/web
godot --headless --export-release Web dist/web/index.html
python3 -m http.server 8080 --directory dist/web
```

Abra http://localhost:8080 no navegador.
