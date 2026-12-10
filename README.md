# MooMoo 3D — alpha de teste

Base nativa Luanti C++ e VoxeLibre Lua com mapa procedural próprio, fauna selvagem e subsolo até Y=-64.

## Testar no Windows x64

Abra [Actions — MooMoo playable Windows alpha](https://github.com/SrTristeSad/teste/actions/workflows/moomoo-playable.yml), escolha uma execução concluída com o job windows-package aprovado e baixe o artefato MooMoo3D-Windows-x64. Extraia tudo e execute JOGAR-MOOMOO.bat. Crie um mundo novo com gerador singlenode e dano ativado.

O pacote de teste usa o executável oficial Luanti 5.18.0 verificado por SHA256, com o jogo Lua preparado e o perfil MooMoo. Não é a recompilação personalizada C++ da Base3D. O job native-smoke compila o servidor fixado e testa geração real em mundo descartável.

## Código

```sh
git clone --recurse-submodules https://github.com/SrTristeSad/teste.git
cd teste
python3 scripts/prepare_native.py
```

[Mapa e mineração](docs/MUNDO.md) · [Fauna](docs/FAUNA.md) · [Documentação original](docs/BASE3D_ORIGINAL.md).
