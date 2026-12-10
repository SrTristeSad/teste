# Mundo MooMoo 3D

Gerador inicial para novos mundos singlenode: arena horizontal de 512×512 (x/z -256..255), rio central reto de 16 blocos, dois lagos, norte nevado, sul desértico, florestas e planícies. Geração por seed, relevo suave e recursos minerais e árvores em agrupamentos. Sem pontes automáticas ou dungeons nativos. Cavernas são geradas pelo próprio MooMoo, não pelo gerador do motor. Limite lógico horizontal com correção de posição; margem técnica de geração 320. Spawn inicial em (0,4,40), dia permanente (meio-dia). Fauna usa biomas do gerador. Aplicar scripts/prepare_native.py antes do build; criar mundo novo. Não converte mundos existentes. Ainda faltam validação no motor, acabamento de transições e bloqueio explícito dos portais. Não há promessa de fidelidade visual ao conceito.

## Recursos renováveis

Arbustos nas planícies e florestas: clique direito para colher duas maçãs, renovação após 60 s. Árvores (180 s), rochas superficiais e cactos (120 s), arbustos destruídos (60 s) são restaurados por âncora natural, quando a região estiver carregada, sem substituir blocos de construção ou áreas protegidas. O agendamento persiste em armazenamento do mundo. Minérios do subsolo não regeneram. A área inicial tem raio de 20 blocos sem geração natural de animais nem ataques da fauna agressiva; não impede PvP. Tempos são provisórios. Testes estáticos e de layout foram adicionados ao CI; execução no motor ainda pendente.

## Subsolo e mineração

Subsolo até Y=-64, com rocha indestrutível no fundo. Três níveis de galerias (Y aproximados -16, -34, -52), câmaras e conexões verticais, quatro entradas naturais inclinadas fora do rio, dos lagos e da região inicial. Camada rochosa preservada sob a água. Carvão, ferro, ouro e diamante em veios determinísticos; ouro abaixo de Y=-24 e diamante abaixo de Y=-44. Minérios subterrâneos não regeneram. Sem novos mobs, dungeons ou dimensões. Os testes de layout verificam entradas, profundidades, proteção da água e presença dos quatro minérios; ainda é necessário validar no motor. Criar mundo novo para receber toda a geração.

Limite confirmado: Y=-64. A rocha do fundo não pode ser escavada nem no modo Criativo. O perfil Windows agora seleciona singlenode por padrão. Consulte o README para o pacote de teste e os relatórios de geração real.

Margens do rio niveladas em Y=1, por 24 blocos em cada lado. Água com tonalidade verde-amarronzada e visibilidade subaquática reduzida, sem alteração de pesca, natação ou dano. O pacote Windows passa a usar Luanti 5.18.1; a revisão C++ fixada do repositório não foi alterada.
