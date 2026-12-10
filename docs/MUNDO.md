# Mundo MooMoo 3D

Gerador inicial para novos mundos singlenode: arena horizontal de 512×512 (x/z -256..255), rio central reto de 16 blocos, dois lagos, norte nevado, sul desértico, florestas e planícies. Geração por seed, relevo suave e recursos minerais e árvores em agrupamentos. Sem pontes automáticas, cavernas ou dungeons nativos. Limite lógico horizontal com correção de posição; margem técnica de geração 320. Spawn inicial em (0,4,40), dia/noite 5 minutos. Fauna usa biomas do gerador. Aplicar scripts/prepare_native.py antes do build; criar mundo novo. Não converte mundos existentes. Ainda faltam validação no motor, acabamento de transições e bloqueio explícito dos portais. Não há promessa de fidelidade visual ao conceito.

## Recursos renováveis

Arbustos nas planícies e florestas: clique direito para colher duas maçãs, renovação após 60 s. Árvores (180 s), rochas superficiais e cactos (120 s), arbustos destruídos (60 s) são restaurados por âncora natural, quando a região estiver carregada, sem substituir blocos de construção ou áreas protegidas. O agendamento persiste em armazenamento do mundo. Minérios do subsolo não regeneram. A área inicial tem raio de 20 blocos sem geração natural de animais nem ataques da fauna agressiva; não impede PvP. Tempos são provisórios. Testes estáticos e de layout foram adicionados ao CI; execução no motor ainda pendente.
