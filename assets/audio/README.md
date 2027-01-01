# Sons provisórios do caminhão

Os quatro arquivos WAV foram sintetizados para o Estrada Life e já estão ligados aos nós de `pecas/caminhao.tscn`:

- `motor_loop.wav`: motor contínuo, com loop configurado na importação.
- `freio_ar.wav`: som de freio.
- `impacto.wav`: batida curta.
- `entrega_ok.wav`: confirmação curta.

São efeitos provisórios sintetizados e podem ser trocados no Inspector por gravações próprias ou licenciadas. A simulação atual não possui colisões físicas com o cenário; a função `registrar_impacto(delta_velocidade)` está disponível para integrar quando essas colisões forem adicionadas.
