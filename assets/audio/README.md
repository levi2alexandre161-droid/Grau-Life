# Áudio do caminhão

Adicione sons próprios ou licenciados e configure o campo Stream nos nós de áudio de `pecas/caminhao.tscn`:

- `motor_loop.ogg`: motor contínuo com loop ativado na importação.
- `freio_ar.ogg`: chiado curto de freio.
- `impacto.ogg`: batida curta.
- `entrega_ok.ogg`: confirmação curta.

Esses nomes são sugestões; WAV também é aceito. Os arquivos de som não acompanham o projeto. A simulação atual não tem colisões físicas, mas o controlador aceita `registrar_impacto(delta_velocidade)` para uma física futura.
