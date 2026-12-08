# NeuralRuby application releases / Wydania aplikacji NeuralRuby

This release plan tracks the separate NeuralRuby repository. See its [README](https://github.com/InzLukaszFuszara/NeuralRuby/blob/main/README.md#wydania-aplikacji), [packaging issue #13](https://github.com/InzLukaszFuszara/NeuralRuby/issues/13) and [GitHub Releases](https://github.com/InzLukaszFuszara/NeuralRuby/releases).

| Platform | Expected asset | Verification |
| --- | --- | --- |
| Linux x86_64 | `NeuralRuby-<version>-linux-x86_64.AppImage` | Launch from a clean Linux environment and run a Ruby smoke script. / Uruchom w czystym środowisku Linux i wykonaj skrypt testowy Ruby. |
| Windows x86_64 | `NeuralRuby-<version>-windows-x86_64.exe` | Run on a clean Windows x86_64 system and verify native extension loading. / Uruchom na czystym Windows x86_64 i sprawdź ładowanie rozszerzenia natywnego. |

The upstream plan targets a packaging preview at 0.7.0 and stable packages at 1.0.0. Tag-triggered GitHub Actions should build from the matching source tag, package the launcher, required Ruby runtime and native extension, and attach binaries and SHA-256 checksums to the release. Include PL/EN launch, installation and Vulkan 1.2 requirements. Record physical Vulkan verification before labeling the assets stable.

PL — Plan NeuralRuby przewiduje podgląd pakietów w 0.7.0 i stabilne pakiety w 1.0.0. GitHub Actions ma budować pliki dla odpowiedniego tagu, pakować program uruchamiający, środowisko Ruby i rozszerzenie natywne oraz dołączać pakiety i sumy SHA-256 do wydania. Każde wydanie powinno mieć instrukcję PL/EN, wymagania Vulkan 1.2 i wynik testów na fizycznej karcie przed oznaczeniem wydania jako stabilne.
