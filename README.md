# Freshly Visuals

**[Download shader ZIP / Скачать шейдер](https://github.com/Y0kubari/freshly-visuals/releases/download/v1.0.0-beta.1/Freshly-Visuals-26.3-1.0.0-beta.1.zip)** · [Release notes](https://github.com/Y0kubari/freshly-visuals/releases/tag/v1.0.0-beta.1) · [English](#english) · [Русский](#русский)

**Minecraft Java Edition 26.3 · Iris · 1.0.0-beta.1**

Install [Iris](https://modrinth.com/mod/iris), open **Video Settings → Shader Packs** and drop the ZIP into the pack folder. Select **Freshly Visuals** and apply. Keep the ZIP intact.

Установите [Iris](https://modrinth.com/mod/iris), откройте папку пакетов через **Настройки графики → Шейдеры** и положите туда ZIP без распаковки. Выберите **Freshly Visuals** и примените изменения.

**NOT AN OFFICIAL MINECRAFT PRODUCT. NOT APPROVED BY OR ASSOCIATED WITH MOJANG OR MICROSOFT.**

## English

Walk from a forest to the coast and watch the daytime sky shift above the water. At dusk, hold a torch in either hand, then drop it to light the path behind you. Freshly Visuals keeps the block shapes of Minecraft visible in the lighting, right down to the optional pixel grid along each shadow.

### Light and shadows

- **Pixel shadows.** Open **Shadows**, leave **Dynamic shadows** on and enable **Pixel shadows**. The shadow edge snaps to a grid on the block surface. Choose **8** pixels per block for chunky steps, **16** to match standard textures or **32** for finer detail. Pixel shadows are off by default. Shadow distance and shadow map resolution are separate settings.
- **Moving lights.** Items in either hand and up to 32 nearby dropped items can light their surroundings. A torch casts warm light while a soul lantern gives a cooler tint. Adjust the reach and brightness of held and dropped lights independently under **Lighting → Dynamic lighting**. LambDynamicLights is optional.
- **Sunlight and moonlight.** Dynamic shadows also enable light shafts in air and water. Set moonlight and ambient night brightness separately so a new moon can still leave enough light to navigate. Selected texture details glow in the dark.

### Sky, water and resource packs

- **Biome sky color** blends between six daytime palettes for dry regions, mountains, coasts, humid landscapes, flowering biomes and woodlands. Other biomes use the base sky. The default strength is **0.8**. Set it to **0.0** to disable the tint. Night colors stay unchanged.
- **Custom sun and moon.** Enable your resource pack in Minecraft. **Atmosphere → Resource pack sun and moon** is on by default and uses the active pack’s celestial textures. Turning it off restores the shader’s sun. The moon still uses the game’s active texture. Custom skyboxes are outside the scope of this setting.
- **Water.** Tune surface reflections, reflection blur, ripples, shallow and deep water clarity, and underwater fog. Biome water tint blends in the color supplied by Minecraft or your resource pack.

### Caves, Nether and End

- **Caves** have independent controls for ambient brightness, distant darkness and drifting dust.
- **The Nether** has biome-tinted low mist, adjustable fog, lava brightness, glow and ember intensity.
- **The End** offers periodic flashes, steady light or no flashes. Adjust the interval, duration, intensity and halo independently of the sky and island haze.
- **Finishing touches** include exposure, contrast, saturation, vibrance, bloom, edge smoothing and terrain anisotropic filtering up to 8×.

### Optional mods

- **More Cloud Layers.** Cloud height moves all layers together. Cloud opacity changes their transparency. Configure the number and spacing of individual layers in the mod.
- **Voxy.** Experimental distant terrain in the Overworld and Nether, with distant water in the Overworld. The End has no dedicated Voxy integration.
- **Litematica + MaLiLib.** **Schematic brightness** adjusts full-bright preview blocks. It does not change outlines. The local test setup uses a separate **Schematic Shader Fix 1.2.1** build for schematic geometry and overlay lines with Iris. The slider alone cannot restore missing geometry.
- **Axiom.** Translucent Replace previews in the test setup use the separate **VV Axiom Preview 1.0.0** add-on for Axiom 6.1.5 and Iris 1.11.7. Neither preview add-on is bundled with the shader.

### Installation

1. Install [Iris](https://modrinth.com/mod/iris) and its dependencies for Minecraft Java 26.3. Your graphics driver must support compute shaders and shader storage buffer objects (SSBOs).
2. Open **Video Settings → Shader Packs → Open Shader Pack Folder**. Copy **Freshly-Visuals-26.3-1.0.0-beta.1.zip** into that folder without extracting it.
3. Select the pack and apply. The settings menu supports English and Russian. No extra resource pack is required.

## Русский

Пройдите из леса к морю и посмотрите, как меняется оттенок дневного неба. В сумерках возьмите в руку факел и бросьте его на тропинку. Свет останется там, где лежит факел. А если включить пиксельные тени, их края будут совпадать с сеткой на гранях блоков.

### Свет и тени

- **Пиксельные тени.** В разделе **«Тени»** оставьте включёнными «Динамические тени» и включите «Пиксельные тени». Параметр «Пикселей на блок» задаёт размер ступенек на границе тени. **8** даёт крупные ступени, **16** соответствует стандартным текстурам, **32** делает край детальнее. По умолчанию пиксельные тени выключены. Дальность теней и разрешение карты теней настраиваются отдельно.
- **Динамический свет.** Светятся предметы в обеих руках и до 32 выпавших предметов рядом с камерой. Факел даёт тёплый свет, а фонарь душ — холодный. В разделе **«Освещение → Динамический свет»** можно отдельно настроить яркость и радиус для предметов в руках и на земле. LambDynamicLights для этого не нужен.
- **Солнце и луна.** При включённых динамических тенях видны солнечные лучи в воздухе и под водой. Яркость лунного света и общая освещённость ночью регулируются отдельно. Некоторые детали текстур светятся в темноте.

### Небо, вода и ресурспаки

- **Цвет неба по биомам.** Днём шейдер плавно переключает шесть палитр для засушливых мест, гор, побережий, влажных и цветущих биомов, а также лесов. Остальные биомы сохраняют базовое небо. По умолчанию сила эффекта равна **0.8**. Значение **0.0** отключает окрашивание. Ночью палитра не меняется.
- **Свои солнце и луна.** Подключите ресурспак в Minecraft. В разделе **«Атмосфера»** уже включена опция **«Солнце и луна из ресурспака»**. Если её отключить, шейдер нарисует своё солнце. Луна сохранит активную игровую текстуру. На замену всего неба эта настройка не распространяется.
- **Вода.** Отдельно регулируются сила и размытие отражений, рябь, прозрачность мелководья и глубины, плотность подводного тумана. К базовому цвету воды можно подмешать оттенок биома из игры или ресурспака.

### Пещеры, Незер и Энд

- **В пещерах** можно осветлить участки вдали от факелов, затемнить дальние стены и настроить видимость пыли в воздухе.
- **В Незере** цвет низкой дымки зависит от биома. Настраиваются густота тумана, яркость лавы, свечение и интенсивность искр.
- **В Энде** можно выбрать периодические вспышки, постоянное освещение или отключить вспышки. Интервал, длительность, яркость и ореол регулируются отдельно от неба и дымки между островами.
- **Цвет и резкость.** Доступны экспозиция, контраст, насыщенность, сочность, свечение, сглаживание краёв и анизотропная фильтрация текстур рельефа до 8×.

### Совместимость с модами

- **More Cloud Layers.** «Высота облаков» перемещает все слои вместе, «Плотность облаков» меняет их прозрачность. Число слоёв и расстояния между ними задаются в самом моде.
- **Voxy.** Экспериментальная поддержка дальнего рельефа в обычном мире и Незере. В обычном мире предусмотрена и дальняя вода. В Энде отдельной интеграции с Voxy нет.
- **Litematica и MaLiLib.** «Яркость схемы» влияет на блоки предпросмотра с полной освещённостью. Яркость контуров при этом не меняется. Для отображения геометрии и линий поверх схем с Iris в тестовом профиле установлена отдельная сборка **Schematic Shader Fix 1.2.1**. Если блоки схемы пропали, одна регулировка яркости их не вернёт.
- **Axiom.** Для полупрозрачного предпросмотра в режиме замены в тестовом профиле используется дополнение **VV Axiom Preview 1.0.0** для Axiom 6.1.5 и Iris 1.11.7. Оба дополнения для схем и предпросмотра устанавливаются отдельно.

### Установка

1. Установите [Iris](https://modrinth.com/mod/iris) и его зависимости для Minecraft Java 26.3. Видеодрайвер должен поддерживать вычислительные шейдеры и SSBO.
2. В настройках графики откройте меню шейдеров и папку пакетов. Скопируйте в неё **Freshly-Visuals-26.3-1.0.0-beta.1.zip** без распаковки.
3. Выберите пакет и примените изменения. Настройки доступны на русском и английском языках. Дополнительный ресурспак не требуется.

## Credits / Авторы

Y0kubari · GPL-3.0-only · [Issues / Сообщить об ошибке](https://github.com/Y0kubari/freshly-visuals/issues)

The emissive lookup table is based on [Glowing-OF v0.5.0](https://modrinth.com/resourcepack/glowing/version/vgkAqxZJ) by 7777777_4547 under GPL-3.0-only. The ZIP includes the original pack, license and conversion script.

AI assisted with parts of the code and page text. ИИ использовался при подготовке части кода и текста страницы.

## Downloads and source

Choose the **Freshly-Visuals-26.3-1.0.0-beta.1.zip** release asset. GitHub’s automatic source archives have an extra folder around `shaders/`.

В разделе Releases скачайте файл с названием Freshly-Visuals. В автоматически созданных архивах Source code папка `shaders/` вложена ещё на один уровень.

Run `python tools/package.py` from the repository root with Python 3.10+ to validate the pack and build the ZIP and SHA-256 file in `dist/`. The lookup table is included. To regenerate it, install Pillow < 14 and run `python Glowing-source/build.py "path/to/26.3-client.jar"` with your own client.

For bug reports, include the GPU, driver, Iris and shader versions, active resource packs and steps to reproduce. Remove personal data from logs.

[License](LICENSE) · [Third-party notices](NOTICE.md)
