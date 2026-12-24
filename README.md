# FastTracker v1.15f (resourced) для ZX Spectrum

Исходники и материалы музыкального редактора **FastTracker v1.15f**
(ReSOURCED версия) для ZX Spectrum с поддержкой AY-3-8910.

Code & Engine: **Sand/MhM & Orion/DR**  
Release: **Himik's ZxZ/PoS-WT**, 31.12.2024

## Структура репозитория

- `src/` — исходники редактора (`src/main.asm` — точка входа сборки),
  модули редактора (keyboard, image, sample), исходник плеера `play115.asm`
  и вспомогательные ассемблерные файлы.
- `inc/` — подключаемые библиотеки (`BasicLib.asm`, `dzx0_standard.asm` и др.).
- `pack/` — сжатые блоки плееров (`ftr10.zx0`, `ftr14.zx0`, `ftr16.zx0`),
  исходные `ftr10/14/16`, упаковщики ZX0/MegaLZ и скрипт перепаковки.
- `scripts/` — скрипты сборки для Windows, Linux и macOS.
- `.vscode/tasks.json` — задача сборки для VS Code.
- `FastTracker1-15f.trd`, `fasttracker1-15f.zip` — готовый релиз.
- `FastTracker_help.txt`, `ftrHELP.W.txt`, `utf8_ftrHELP.W.txt` — справка.
- `FT1-15player_src.asm` (он же `DOSplay115.asm`) — исходник плеера.
- `TurtlesU!.pt3` — тестовый модуль, `sshot_*.png` — скриншоты.

Файлы `.env`, `build/`, `work.trd`, а также локальные каталоги
`sand/` и `unreal/` (эмулятор и песочница) в репозиторий не входят.

## Сборка

Требуется [sjasmplus](https://github.com/z00m128/sjasmplus) (с параметром
`--fullpath --inc=.`). Для автоматического запуска собранного снапшота
можно указать эмулятор Unreal Speccy (необязательно).

1. Скопируйте `.env.example` в `.env` и при необходимости поправьте пути:

   ```ini
   PROJECT_NAME=FastTracker
   PATH_TO_SJASMPLUS=..\sjasmplus\sjasmplus.exe
   PATH_TO_AUTORUN=unreal\unreal.exe
   COPY_SNAPSHOT_TO=build\qsave1.sna
   COPY_LABELSLIST_TO=unreal\user.l
   ```

2. Запустите сборку:

   - Windows: `scripts\compile.bat`
   - Linux: `./scripts/compile-linux.sh`
   - macOS: `./scripts/compile-macos.sh`
   - либо задача VS Code `build` (`Ctrl+Shift+B`)

Результат появляется в `build/`: `FastTracker.sna`, `FastTracker.labels`,
`ftr10`, `ftr14`, `ftr16`; также собирается образ диска `work.trd`.

Скрипты сборки копируют снапшот и список меток в пути из `.env` и
запускают эмулятор, если он указан. Если эмулятор не нужен, можно
очистить соответствующие строки в локальном `.env` / не выполнять
запуск вручную.
