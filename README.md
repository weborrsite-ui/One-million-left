# ONE MILLION LEFT

Private, spielbare Alpha 0.1.0 für Godot 4.7.2 mit GDScript und Compatibility-Renderer. Das Spiel funktioniert offline ohne Konto. Es gibt keine öffentliche Veröffentlichung und keine Telemetrie.

## Aktueller Teststand

Der [private Build zu 0be5080](https://github.com/weborrsite-ui/One-million-left/actions/runs/51359164168) enthält die drei Exporte. Der automatisierte Testlauf meldete 1.338 bestandene Prüfungen. Mit simulierten Fingertipps wurden lokal auch die Titelansicht, Charakterwahl, Einleitung, erste Schicht und eine richtige Abwehr durchlaufen. Ein zusätzlicher lokaler Durchlauf ohne Grafikausgabe wechselte 300-mal zwischen Prüfansichten für 60 Kunden. An fünf Messpunkten blieben 309 aktive und null verwaiste Szenenknoten im Baum. Das ist kein Langzeitnachweis.

### Private Downloads

[Android-APK im ZIP](https://github.com/weborrsite-ui/One-million-left/actions/runs/51359164168/artifacts/17673488533) · [Windows-EXE im ZIP](https://github.com/weborrsite-ui/One-million-left/actions/runs/51359164168/artifacts/17673701973) · [Xcode-Projekt](https://github.com/weborrsite-ui/One-million-left/actions/runs/51359164168/artifacts/17673647107)

Die Links sind an den oben genannten Lauf und seine Aufbewahrungsfrist gebunden. Nach Ablauf kann der Workflow im privaten Actions-Verlauf erneut gestartet werden.

### Starttests

Die Windows-EXE wurde auf einem Windows-Runner ohne Grafikfenster gestartet. Auf einem emulierten Android 15 (x86-64, ANGLE) wurde die signierte APK installiert. Mit abgeschaltetem WLAN und Mobilfunk wurden der erste Bildschirm und die Charakterauswahl nach einem Fingertipp geprüft. Das ist kein Test eines kompletten Durchlaufs auf einem physischen ARM-Gerät. Ein älterer SwiftShader-Treiber im Emulator konnte die GLSL-Programme der Engine nicht verknüpfen. Der Test verwendet deshalb den ANGLE-Treiber und prüft auf Shaderfehler und gerenderte Menüelemente.

![Hauptmenü im Android-Emulator](.github/screens/android-start.png)

![Charakterauswahl im Android-Emulator](.github/screens/android-creation.png)

## Auf dem Android-Gerät starten

1. Im privaten [Actions-Verlauf](https://github.com/weborrsite-ui/One-million-left/actions/workflows/native.yml) einen erfolgreichen Build öffnen.
2. Unter **Artifacts** das Archiv **OneMillionLeft-Android** laden und auf dem Gerät entpacken. Zum Herunterladen muss GitHub Zugriff auf das private Repository erkennen.
3. **OneMillionLeft.apk** im Dateimanager öffnen. Die Testfassung unterstützt Android ab API 24 mit OpenGL ES 3 und den Architekturen ARM64, ARMv7 und x86-64.
4. Im Querformat spielen. In den Einstellungen können Blitze, Jumpscares, Kamerabewegungen und Lautstärke vor dem ersten Start angepasst werden.

**Updates und Spielstände**
Der Build nutzt ein Testzertifikat. Ohne das optionale Actions-Secret `ANDROID_TEST_KEYSTORE` erzeugt jeder Lauf einen neuen Testschlüssel. Ein APK-Update mit anderer Signatur kann Android ablehnen. Beim Deinstallieren gehen lokale Spielstände verloren. Für längere Spieltests bei einer installierten Fassung bleiben. Für fortlaufende interne Updates einmalig einen eigenen, beständigen Android-Testkeystore als Base64 in diesem Secret verwalten. Das Buildskript erwartet die Android-Debug-Konventionen für Alias und Passwort. Keinen produktiven Schlüssel und keine Schlüsseldatei ins Repository einchecken.

Die Windows-Fassung ist eine einzelne x86-64-EXE mit eingebetteten Spieldaten. Sie ist nicht mit einem Windows-Publisherzertifikat signiert. Das Xcode-Artefakt enthält ein unsigniertes natives Projekt für iOS. In Xcode das eigene Team wählen und die Signierung einrichten. Für eine iOS-Geräteinstallation sind macOS, Xcode und gültige Apple-Provisionierung nötig.

## Erste Schicht

Warte hinter der Kasse, bis die Person mit einem Einkauf vor dir steht. Richte den Blick auf die Theke und tippe **Benutzen**. Jede Anomalie besitzt genau ein Zeichen. Schau dir Haltung, Kanal 02, Hund, Aussage und Kassenuhr an. Alle Prüfungen lassen sich ohne Zeitdruck wiederholen. Das Prüfbuch erklärt normale und unmögliche Beispiele. Die Häkchen zeigen, welche Ansichten du bereits geöffnet hast.

- Ohne Zeichen kassieren. Bei genau einem Zeichen abwehren. Fehlalarm kostet 3.200 €. Drei übersehene Anomalien beenden den Lauf.
- Die Umsätze und das Guthaben stehen getrennt unter **Laden → Finanzen**. Vorräte lassen sich bei Bedarf auf Rechnung auffüllen. Das Guthaben darf durch Kosten unter null fallen.
- Alle 16 Entscheidungen endet eine Schicht. 21 sichtbare Umbauten ergeben fünf Stufen. Die Million zählt nach Abzug der Ausgaben. Die Klinik meldet sich, sobald genug Geld verfügbar ist. Weiterspielen führt in den Endlosmodus, Verlassen zur Statistik. Das Schicksal des Hundes bleibt offen.
- Drei versionierte Speicherplätze in `user://`. Die Einstellungen liegen separat. Automatisches Speichern erfolgt unter anderem nach Entscheidungen, Umbauten, beim Pausieren und beim Verlassen. Bei einem abrupten Prozessabbruch können seit dem letzten erfolgreichen Schreibvorgang einige Sekunden fehlen.

| Aktion | PC | Touch |
|---|---|---|
| Gehen und umsehen | WASD und Maus | Joystick links, Wischen rechts |
| Sprint | Umschalt | Sprint |
| Prüfen und interagieren | E | Benutzen mit Werkzeug „Prüfen“ |
| Werkzeug wechseln | Q oder Mausrad | Inventar |
| Werkzeug auslösen | Linksklick | Große Aktionstaste |
| Laden und Umbau | Tab | Laden |
| Hund | F | Hundename |
| Überwachung | C | Monitor oder Ladenmenü |
| Pause | Esc | II |

## Entwicklung

Mit Godot 4.7.2 Stable die Datei `project.godot` öffnen. Alle Dateien für den Spielbetrieb sind lokal. Es werden keine Plugins oder Asset-Downloads beim Spielen benötigt.

- `world/` baut den Laden, die Figuren, Kameras und Materialien aus prozeduraler Geometrie auf. Der 3D-Viewport ist vom scharfen 2D-HUD getrennt. Nur ein Kamerabild ist aktiv.
- `game/indicator.gd` kennt 100 gültige IDs. Jede der fünf Kategorien hat 20 Kombinationen. Ein gewöhnlicher Kunde hat die ID −1. Visuelle oder akustische Hilfen beschreiben dasselbe Zeichen.
- `game/economy_config.gd` enthält Preise, Frequenzen und Multiplikatoren. `game/run.gd` verarbeitet den Lauf. `game/mail.gd` enthält 15 Fortschrittsnachrichten. Das offene Ende ist in `game/ending_controller.gd` gekapselt.
- `ui/` stellt Menüs, HUD, Einstellungen und Filmfilter bereit. Die UI wählt deutsche oder englische Texte. Die fiktive Ladenbeschilderung bleibt deutsch.
- `main.gd` verbindet Welt, Eingabe, Zustände, Szenenwechsel und UI.
- `scripts/test.sh` führt nach `godot --headless --import` die Tests und die deterministische Wirtschaftssimulation aus.
- `scripts/build.sh` exportiert unter Linux mit Godot-Templates, Android SDK und JDK die beiden ausführbaren Fassungen. Die Umgebungsvariablen ANDROID_HOME und JAVA_HOME müssen gesetzt sein. Für den lokalen Build empfiehlt sich ein isoliertes XDG_CONFIG_HOME, da das Skript die Godot-Editorpfade für diese Werkzeuge setzt.
- `scripts/export-ios.sh` erstellt den Xcode-Projektordner im leeren Zielordner. Die temporäre Teamkennung zur Projektvalidierung wird aus dem generierten Projekt entfernt.
- `.github/workflows/native.yml` läuft bei Push auf main oder manuell im privaten Repository. Die drei Pakete bleiben 14 Tage als private Artefakte verfügbar. Die Workflow-Berechtigung ist auf lesenden Zugriff auf die Inhalte beschränkt. Es gibt keinen Release- oder Store-Upload.

## Qualität und verbleibende Arbeit

Der automatisierte Testlauf prüft unter anderem die getrennten Busse, Rendergrößen, gleichzeitige Zeiger, Projektion aller Indikatoren, wiederholbare Speicherstände, neue Schichten, Upgrade-Änderungen an der Szene und Endzustände. Diese Prüfungen ersetzen keine Spieltests durch Menschen.

Die Simulation berücksichtigt reale Wegpunkte, 7 bis 13 Sekunden Prüfzeit, 0,4 % Fehlalarme bei Menschen und den Kauf aller Upgrades. Bei 0,3 % übersehenen Anomalien erreichten 72 von 80 Läufen das Ziel in durchschnittlich 9,55 Stunden für die erfolgreichen Läufe. Der Verkaufsanteil lag bei 24,3 %. Bei 1 % übersehenen Anomalien erreichten 27 von 80 Läufen die Million. Zufallsereignisse, individuelles Erkunden und Zeitverlust durch Wiederholungen sind nicht vollständig modelliert. Die Zielzeit ist damit eine Modellrechnung. Besonders der Schwierigkeitsanstieg muss mit echten Spielenden überprüft werden.

Offen bleiben Langzeittests auf schwächeren Smartphones, Tablets und iOS, eine reale Messung von 30/60 FPS und Speicherverbrauch, die Lesbarkeit aller Effekte mit verschiedenen Grafikoptionen sowie vollständige Durchläufe. Die prozeduralen Stimmen bestehen aus stilisierten Lauten mit geschriebenem Dialog. Anomalien und Schreckmomente verwenden kombinierte Muster. Die Wege, Kollisionen des Begleiters, Gesten und Inszenierung sind vereinfacht. Der Ausbau verändert Grundriss und Einrichtung an festgelegten Stellen. Freies Platzieren aller Möbel, individuell eingesprochene Dialoge und gesonderte Spiegel- oder Schattenkategorien sind nicht enthalten.

## Herkunft und Lizenzen

Modelle, Materialshader, Animationen, UI, Symbol und Klänge sind für dieses Projekt prozedural oder direkt erstellt. Die Schriften [Anton](https://github.com/google/fonts/tree/main/ofl/anton) und [Barlow](https://github.com/google/fonts/tree/main/ofl/barlow) stammen aus Google Fonts und sind unter SIL Open Font License 1.1 eingebunden. Die Lizenztexte liegen in `assets/Anton-OFL.txt` und `assets/Barlow-OFL.txt`. [Godot](https://godotengine.org/license/) steht unter der MIT-Lizenz. Der Lizenztext liegt in `assets/Godot-LICENSE.txt`. Die [Hinweise zu Drittkomponenten von Godot](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt) gelten zusätzlich. Die Lizenzdateien der Schriften und der Engine sind im Spiel unter Credits aufrufbar.
