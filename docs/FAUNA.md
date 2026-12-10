# Fauna inicial

A preparação nativa aplica uma lista permitida no VoxeLibre fixado: porco, vaca, boi, lobo, raposa, bacalhau, salmão e peixe tropical. Outros mobs não têm spawn natural nem ovos registrados; entidades antigas são removidas ao ativar. A raposa é provisória: usa a malha do lobo tingida, comportamento agressivo e spawn florestal. Não remove arquivos upstream. Executar `python3 scripts/prepare_native.py` antes de empacotar. Ainda requer testes em mundo real e revisão de mecanismos especiais de invocação.

Domesticação desativada: lobos não viram cães; porcos não recebem sela, não são montáveis e seus filhotes nascem selvagens; ovos não atribuem dono. Alimentação, reprodução e leite continuam disponíveis. A raposa continua provisória.

## Combate

Vacas e peixes são pacíficos; vacas fogem quando feridas. Bois, porcos, lobos e raposas perseguem jogadores quando detectados, usando a IA de combate nativa, sem precisar receber o primeiro golpe. Continuam sendo animais. Valores provisórios de dano/alcance: boi 6/12, porco 3/8, lobo 4/16, raposa 2/12. Boi é uma entidade distinta da vaca, com malha provisória maior e escura; não dá leite. Domesticação continua desativada. Validação gráfica e balanceamento pendentes.
