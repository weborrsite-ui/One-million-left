# ONE MILLION LEFT

**Alpha 0.5.0** · Godot 4.7.2 · GDScript · Compatibility-Renderer · Deutsch und Englisch

Dein Hund braucht eine Behandlung für eine Million Euro. Deine Eltern haben dir die Schlüssel zu ihrem alten Laden überlassen. Nachts kommen Kunden, die sich nur durch ein einziges unmögliches Zeichen verraten.

![Dein Team mit der spielbaren Figur und dem Hund im Umkleideraum](.github/screens/android-creation.png)

## Neu in 0.5.0

Öffne **Neues Spiel** und wähle unter **Dein Team** die Figur oder den Hund. Tippe auf das Modell oder wechsle über die beiden Reiter. Zum Drehen wischst du über die Vorschau, ziehst mit der Maus oder nutzt die Pfeile. Die Lupe zeigt eine Nahansicht.

- **Spieler** bietet fünf Frisuren und je sechs Farben für Haut, Haare und Jacke. Im Intro erscheint deine Figur. Im Spiel siehst du die gewählte Haut- und Ärmelfarbe, wenn du die Pistole ziehst.
- **Hund** bietet Golden Retriever, Deutschen Schäferhund und Beagle sowie sechs Halsbandfarben. Beide Namen bleiben bei **Zufall** erhalten.
- **Schlüssel annehmen** speichert deine Auswahl und startet das Intro. Du kannst Spielstände aus 0.4.0 fortsetzen. Für die neu hinzugekommenen Merkmale gelten dann die Standardwerte.
- Überarbeitet wurden auch Hauptmenü, Speicherplätze, Pause, Einstellungen, Kameras und Touch-Steuerung.

| Jackenfarbe wechseln | Nahansicht des Schäferhundes |
|---|---|
| ![Blaue statt orangefarbener Arbeitsjacke](.github/screens/android-outfit.png) | ![Rasse und Halsband wählen](.github/screens/android-companion.png) |

## Musik und Schreckmomente aus 0.4.0

- **Nachtschicht** ist ein 88 Sekunden langes Musikstück mit tiefen Streichern, entferntem Klavier und elektronischen Klängen. Zwischen den Durchläufen herrscht 12 bis 28 Sekunden musikalische Stille. Die Musik verrät keine Anomalien.
- **22 neue Geräusche** begleiten unter anderem Regen am Schaufenster, die Tür, das Ablegen der Waren, den Zettel, die Kassenschublade, Stromstörungen und Treffer.
- **Kundenschritte** findest du unter Einstellungen → Audio. Sie starten mit 12 % des bisherigen Pegels. Bei 0 % hörst du weiterhin deine eigenen Schritte. Beide laufen über die Effekte.
- **20 Jumpscares** kombinieren fünf animierte Kreaturen mit vier Bewegungsabläufen. Weder Kreatur noch Bewegung wiederholen sich direkt. Der Schreckton klingt ab, bevor du nach einem Treffer die helle Glocke hörst.
- **Sanfte Jumpscares** unter Einstellungen → Zugang halten die Kreatur auf Abstand und verkürzen die Szene. Kamerawackeln, Bildverzerrung beim Angriff und der zusätzliche Schrei entfallen. Jumpscare-Töne haben einen eigenen Schalter und Regler. Die Bestätigungsglocke bleibt über Effekte hörbar.
- Spielstände und Audioeinstellungen aus 0.3.0 lassen sich weiterverwenden.

## Die Anomalien aus 0.3.0

Die 25 zusätzlichen Anomalien bringen die Gesamtzahl auf 125. Am Monitor kannst du die Nachtsicht umschalten und mit Kanal 06 die Rückseite der Person an der Kasse betrachten. Manche Veränderungen siehst du erst, wenn du zwischen zwei Ansichten wechselst. Nach einem Kameraschreck kannst du den Monitor schließen und normal weiterspielen.

Die [Liste der neuen Fälle mit Bildern](ANOMALIEN.md) verrät die Erkennungsmerkmale. Im Spiel selbst gibt es keine Prüfliste. Die neuen Begegnungen können nach dem Übungseinkauf zufällig auftreten. Spielstände aus 0.2.1 lassen sich fortsetzen.

## Downloads

[Build 0.5.0 auf GitHub Actions](https://github.com/weborrsite-ui/One-million-left/actions/runs/51656858534) · [Alle Builds](https://github.com/weborrsite-ui/One-million-left/actions/workflows/native.yml)

Das Repository und die Build-Ergebnisse sind öffentlich. Für das Herunterladen von Actions-Artefakten verlangt GitHub eine Anmeldung. Das Spiel selbst funktioniert vollständig offline ohne Konto. Es fordert auf Android keine Internetberechtigung an.

| Gerät | Paket | Start |
|---|---|---|
| Android | [OneMillionLeft-Android](https://github.com/weborrsite-ui/One-million-left/actions/runs/51656858534/artifacts/17796747056) | ZIP entpacken und OneMillionLeft.apk öffnen. Im Querformat spielen. Android ab API 24 mit OpenGL ES 3, ARM64, ARMv7 oder x86-64. |
| Windows | [OneMillionLeft-Windows](https://github.com/weborrsite-ui/One-million-left/actions/runs/51656858534/artifacts/17797285849) | ZIP entpacken und OneMillionLeft.exe starten. Die x86-64-Datei enthält die Spieldaten und ist nicht vom Herausgeber signiert. |
| iOS | [OneMillionLeft-Xcode](https://github.com/weborrsite-ui/One-million-left/actions/runs/51656858534/artifacts/17795454504) | Das native Projekt auf einem Mac in Xcode öffnen, ein Team wählen und die Signierung einrichten. Für ein Gerät ist Apple-Provisionierung erforderlich. |

**Android-Updates** benötigen dieselbe Signatur wie die installierte Version. Ohne das optionale Actions-Secret `ANDROID_TEST_KEYSTORE` erzeugt jeder Lauf einen neuen Testschlüssel. Bei einem Signaturkonflikt die installierte App behalten, wenn du deine lokalen Spielstände brauchst. Eine Deinstallation löscht sie. Der Build erwartet das Android-Debug-Format für Alias und Passwort. Geheimnisse gehören weder in den Quellcode noch in die Artefakte.

## Die erste Nachtschicht

![An der Kasse liegt ein Einkauf. Der anvisierte Milchkarton ist weiß umrandet.](.github/screens/checkout.png)

1. Starte ein neues Spiel. Folge den goldenen Pfeilen zu Papas Zettel und richte den Punkt in der Mitte darauf. Wähle **Lesen**.
2. Folge der Spur zurück hinter die Kasse. Der erste Kunde ist ein Mensch. Er legt Milch, Brot und Kaffee auf das Band.
3. Ziele auf einen Artikel. Sobald er weiß umrandet ist, kannst du **Scannen**. Die Reihenfolge ist frei. Mit dem letzten Artikel wird der Einkauf bezahlt.
4. Ab jetzt bist du auf dich gestellt. Du kannst dir Zeit nehmen. Die Kameras erreichst du am Monitor neben dem Band, die Uhr steht direkt an der Kasse. Kunden sprechen von selbst. Achte auch auf den Hund.
5. Eine Anomalie hat genau ein unmögliches Merkmal. Sprich sie nicht an und scanne ihren Einkauf nicht. Wähle die Pistole in Fach 1, richte den Punkt an der Kasse auf die Anomalie und drücke **Schießen**. Auf den kurzen Schreckmoment folgt bei einem Treffer ein heller Bestätigungston.

Ein Schuss auf einen Menschen kostet 3.200 €. Wer den letzten Artikel einer Anomalie scannt, verliert ein Leben. Nach drei verlorenen Leben endet der Durchlauf. Jumpscares lassen sich abmildern und separat leiser stellen. Der Bestätigungston läuft über die Effekte.

![Die Pistole ist in Fach 1 gewählt. Die Aktion wechselt beim Anvisieren auf Schießen.](.github/screens/slot.png)

| Aktion | PC | Touch |
|---|---|---|
| Gehen und umsehen | WASD und Maus | Joystick links, rechts wischen |
| Sprint | Umschalt | Sprint |
| Aktion am Fadenkreuz | E oder linke Maustaste | Angezeigte Aktion antippen |
| Pistole ziehen oder wegstecken | 1 oder Mausrad | Fach 1 unten in der Mitte |
| Monitor oder Hund | Hinsehen und E drücken | Hinsehen und die Aktion antippen |
| Nachtsicht am Monitor | N, frei belegbar | Nachtsicht oben rechts |
| Pause | Esc | II |

### Fortschritt und frühere Spielstände

Eine Schicht dauert 16 Entscheidungen. Die Schwierigkeit wächst mit der Zahl der Kunden. Es gibt keine Umbauten, Putzaufgaben oder Warenbestellungen mehr. Büro und Lager sind abgesperrt. Bei einer Million Euro verfügbarem Guthaben meldet sich die Klinik. Du kannst den Laden verlassen oder im Endlosmodus weiterspielen. Die Geschichte des Hundes bleibt offen.

Das Spiel speichert unter anderem nach jedem gescannten Artikel, jeder Entscheidung und beim Pausieren. Drei lokale Plätze und die separaten Einstellungen liegen in `user://`. Spielstände aus 0.1.0 setzen an der Kasse ohne Tutorial wieder ein. Guthaben, Leben, Schichten und Story bleiben erhalten. Frühere Umbau- und Bestandsdaten entfallen. Für die Pfeilspur einen neuen Spielstand verwenden.

## Entwicklung

Mit Godot 4.7.2 Stable die Datei `project.godot` öffnen. Alle Ressourcen für das Spiel liegen im Projekt.

- `world/` baut den Laden, die Figuren und die facettierten Modelle. `tutorial.gd`, `belt.gd` und `pistol.gd` steuern Pfeilspur, Waren und Pistole. Die Überwachung rendert nur den jeweils geöffneten Kanal.
- `game/indicator.gd` verwaltet 125 Anomalie-IDs. Eine normale Person hat die ID −1. Der einzelne Hinweis kann am Körper, in der Kamera, am Hund, im Dialog, an der Uhr oder an einer Ware auftauchen. `world/manifestation.gd` erzeugt die neuen Modelle und Animationen jeweils für die aktuelle Begegnung. Die bisherigen IDs 0 bis 99 bleiben unverändert.
- `game/economy_config.gd` enthält Preise, Frequenzen und Multiplikatoren. `game/run.gd` verarbeitet den Lauf. `game/mail.gd` enthält 15 Fortschrittsnachrichten. Das offene Ende ist in `game/ending_controller.gd` gekapselt.
- `ui/` stellt Menüs, HUD, Einstellungen und Filmfilter bereit. Die 3D-Welt erhält ein sichtbares Pixelraster. Die Oberfläche bleibt davon unabhängig. Die Ladenbeschilderung ist überwiegend deutsch.
- `world/dread.gd` steuert die 3D-Modelle, die Bewegungen und den Zeitpunkt der Schockklänge. `game/sound.gd` verwaltet acht Godot-Audiobusse, die Musikpausen und die Lautstärkeabsenkung während der Schreckmomente.
- `world/clerk.gd` baut die Spielfigur für die Vorschau und das Intro. `world/fitting.gd` richtet die Szene ein und steuert die Kamera. `ui/fitting_panel.gd` verwaltet die Auswahl und `ui/glyph.gd` zeichnet die Symbole.
- `main.gd` verbindet Welt, Eingabe, Zustände, Szenenwechsel und UI.
- `godot --headless --import` importiert Ressourcen. Danach führt `bash scripts/test.sh` die Tests und die deterministische Wirtschaftssimulation aus.
- `scripts/build.sh` exportiert mit Godot-Templates, Android SDK und JDK unter Linux die APK und die EXE. ANDROID_HOME und JAVA_HOME müssen gesetzt sein. Für den lokalen Build empfiehlt sich ein isoliertes XDG_CONFIG_HOME, da das Skript die Godot-Editorpfade für diese Werkzeuge setzt.
- `scripts/export-ios.sh` erstellt den Xcode-Projektordner im leeren Zielordner. Die temporäre Teamkennung zur Projektvalidierung wird aus dem generierten Projekt entfernt.
- `.github/workflows/native.yml` läuft bei Push auf main oder manuell. Die drei Pakete bleiben 14 Tage als Actions-Artefakte verfügbar. Die Berechtigung des Workflow-Tokens beschränkt sich auf Lesezugriff für den Code. Es erfolgt kein Store-Upload.

## Tests und Grenzen

Die exportierte Windows-EXE startete auf einem Windows-Runner ohne Grafikfenster. Im Android-15-Emulator (x86-64, ANGLE) wurde die signierte APK bei deaktiviertem WLAN und Mobilfunk installiert. Der Test wechselte per Fingertipp vom [Titel](.github/screens/android-start.png) über die [Charakterwahl](.github/screens/android-creation.png) zur ersten Schicht und betätigte Fach 1. In der Vorschau prüfte der Test den Wechsel auf die blaue Jacke und die Nahansicht des Hundes. Der Emulator musste einen Shader beim Start neu kompilieren. Die folgenden Aufnahmen stammen aus diesem Test.

| Tutorial im Laden | Auswahl in Fach 1 |
|---|---|
| ![Goldene Pfeilspur zum Zettel](.github/screens/android-tutorial.png) | ![Die Pistole bleibt nach dem Antippen in der Hand](.github/screens/android-equipped.png) |

2.209 automatische Prüfungen decken unter anderem die Charaktervorschau, das Drehen, das Speichern von Namen und Aussehen, die Übernahme älterer Spielstände, die 125 Hinweis-IDs, sechs Kameras bei ein- und ausgeschalteter Nachtsicht, 20 Schreckvarianten in voller und reduzierter Intensität, Audiobusse, Touch-Eingaben, den Weg zur Kasse, alle zwölf Produkttypen, den Einzelscan, Spielstandwechsel, drei Leben und das Millionenziel ab. In einem lokalen Test mit zehn Durchgängen durch die Personalisierung blieben nach der Rückkehr ins Hauptmenü jeweils 635 aktive und null verwaiste Szenenknoten. In einem zweiten Test mit 125 Kunden und 750 Kameraaufrufen blieben es an allen fünf Messpunkten 759 aktive und null verwaiste Szenenknoten. Die Oberfläche wurde auch in den Seitenverhältnissen 20∶9 und 4∶3 bei 125 % Textgröße gerendert.

Eine lokale Pegelmessung mit identischem Schrittgeräusch ergab rund 18 dB Absenkung auf dem Kundenkanal. Bei 0 % blieben Kundenschritte, Musik und Schreckton im jeweiligen Messfenster stumm. Die Bestätigungsglocke blieb bei stummem Schreckton hörbar.

Die Wirtschaftssimulation rechnet mit 8 bis 13 Sekunden Beobachtung, 1,6 Sekunden pro Scan und 0,4 % Fehlalarmen bei Menschen. Bei 0,3 % übersehenen Anomalien erreichten 76 von 80 Läufen das Ziel. Die erfolgreichen Läufe dauerten im Mittel 9,30 Stunden bei 24,6 % Verkaufsanteil. Bei 1 % übersehenen Anomalien waren 36 von 80 Läufen erfolgreich. Die Werte hängen stark von Spieltempo und Fehlerquote ab. Die angestrebten 8 bis 10 Stunden müssen in echten Durchläufen überprüft werden.

Langzeittests auf schwächeren Smartphones, Tablets und iOS sowie Messungen zu Bildrate und Speicherverbrauch stehen aus. Die Stimmen sind stilisierte Laute mit geschriebenem Dialog. Anomalien und Schreckmomente verwenden kombinierte Muster. Die Wege, Kollisionen des Begleiters, Gesten und Inszenierung sind vereinfacht. Gesonderte Spiegel- oder Schattenkategorien sind nicht enthalten.

## Herkunft und Lizenzen

Die Musik und die 22 Geräuschdateien in `assets/audio/` wurden mit OpenAI Sound für das Spiel erzeugt, geschnitten, in der Lautstärke angepasst und nach Ogg Vorbis konvertiert. Der Regen enthält eine Überblendung für die Endlosschleife. Die übrigen Effekte, darunter Schritte und Hundelaute, erzeugt Godot zur Laufzeit. Modelle, Materialshader, Animationen, Oberfläche und Symbol wurden für das Projekt erstellt.

Die Schriften [Anton](https://github.com/google/fonts/tree/main/ofl/anton) und [Barlow](https://github.com/google/fonts/tree/main/ofl/barlow) stammen aus Google Fonts und sind unter SIL Open Font License 1.1 eingebunden. Die Lizenztexte liegen in `assets/Anton-OFL.txt` und `assets/Barlow-OFL.txt`. [Godot](https://godotengine.org/license/) steht unter der MIT-Lizenz. Der Lizenztext liegt in `assets/Godot-LICENSE.txt`. Die [Hinweise zu Drittkomponenten von Godot](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt) gelten zusätzlich. Die Lizenzdateien der Schriften und der Engine sind im Spiel unter Credits aufrufbar.
