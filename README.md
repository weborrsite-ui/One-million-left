# ONE MILLION LEFT

**Alpha 0.9.15 · Windows x64 · Godot 4.7.2 · GDScript · Compatibility-Renderer**

Dein Hund Hapsi braucht eine Behandlung für eine Million Euro. Deine Eltern haben dir die Schlüssel zu ihrem alten Laden überlassen. Nachts kommen Kunden, die sich nur durch ein einziges unmögliches Zeichen verraten.

![Der Nachtmarkt bei Regen im Hauptmenü](.github/screens/title.png)

## Windows-Download

[OneMillionLeft.exe herunterladen](https://github.com/weborrsite-ui/One-million-left/releases/download/v0.9.15/OneMillionLeft.exe) · [SHA-256](https://github.com/weborrsite-ui/One-million-left/releases/download/v0.9.15/SHA256SUMS)

Die EXE enthält alle Spieldaten. Du kannst sie direkt starten und offline spielen. Windows kann bei der unsignierten Datei einen unbekannten Herausgeber melden. Das Spiel nutzt drei lokale Speicherplätze im Ordner `%APPDATA%\Godot\app_userdata\ONE MILLION LEFT`. Es braucht weder ein Konto noch eine Installation.

**Hinweis zu Schreckmomenten**
Das Spiel enthält plötzliche laute Geräusche, flackerndes Licht und stilisierte Blutspuren. Unter **Einstellungen → Audio** regelst du die Lautstärke der Jumpscares unabhängig. Unter **Zugang** kannst du sanfte Jumpscares und reduzierte Blitze wählen. Im sanften Modus bleibt die Kreatur weiter weg. Standbild, zweiter Sprung, zusätzliche Aufprallgeräusche und Blutspritzer entfallen.

Jumpscares treten auf, wenn du eine Anomalie triffst, ihren Einkauf abschließt oder eine versteckte Gestalt länger direkt ansiehst. Kurz vor dem Angriff bleibt das Bild einen Moment stehen. Die Kreatur springt innerhalb von 81 bis 134 Millisekunden ins Blickfeld. Vier menschliche Gesichter verteilen sich auf acht Modelle mit je vier Anflugrichtungen. Kaltes Licht wandert über die Haut und ein rotes Gegenlicht zeichnet die Konturen nach. Beim zweiten Angriff bewegen sich Kiefer und Klauen im Takt mit einem weiteren Geräusch. Bei einem erfolgreichen Treffer folgt der Bestätigungston.

## Vor dem Spielstart

Wähle oben rechts über die Flaggen Deutsch, Englisch oder Französisch. Die Sprache kannst du später im Pausenmenü wechseln. Untertitel erscheinen in Zwischensequenzen und wenn Kunden an der Kasse sprechen. Geräusche werden ohne Text abgespielt.

| Figur erstellen | Hund auf dem Parkplatz wählen |
|---|---|
| ![Figur in der Umkleide](.github/screens/clerk.png) | ![Drei Hunde vor dem Markt](.github/screens/parking.png) |

1. Gib deinen Namen ein. Wähle Hautfarbe, Frisur, Haarfarbe und Jacke. Ziehe mit der Maus über die Vorschau, um deine Figur zu drehen. Die Lupe zeigt eine Nahansicht.
2. Drücke **Weiter**. Golden Retriever, Deutscher Schäferhund und Beagle warten auf dem Parkplatz. Fahre mit der Maus über einen Hund, damit er sich dreht. Mit **Esc** kannst du vor der Auswahl zur Figur zurückkehren.
3. Klicke direkt auf einen der drei Hunde. Damit wählst du Hapsis Rasse, speicherst das Spiel und startest das Intro. In den Zwischenszenen blätterst du per Linksklick, Leertaste oder Eingabe weiter. **Überspringen** findest du unten rechts.

Die Tierklinik, Mama und Papa haben jeweils eine eigene Stimme. Du hörst einmal pro Szene ein wortloses Gemurmel und kannst in Ruhe weiterlesen. Unter **Einstellungen → Audio → Stimmen** regelst du die Lautstärke. Beim Weiterklicken wechselt die Stimme sofort.

| Nachricht der Klinik | Mamas Schlüssel | Papas Zettel |
|---|---|---|
| ![Hapsi blickt hoch](.github/screens/clinic.png) | ![Die Schlüssel schwingen](.github/screens/keys.png) | ![Hapsi läuft zur Rückwand](.github/screens/aisle_intro.png) |

## Nachts an der Landstraße

Der Nachtmarkt steht an einer Landstraße zwischen einem alten Wasserturm und einem Bahnviadukt. Auf dem rund 60 × 55 Meter großen Gelände führen Wege hinter den Markt zur Anlieferung und zum Werkhof. Neben dem Markt steht jetzt eine Tankstelle mit vier Zapfsäulen. Gegenüber der Bushaltestelle leuchtet das Motelschild. Am Waldrand liegen Holzstapel, Absperrungen und ein Containerplatz. Tankstelle, Motel und die neuen Verkaufsstände dienen als Kulisse.

| Tankstelle | Motel |
|---|---|
| ![Zapfsäulen im Regen](.github/screens/pump.png) | ![Motel an der Landstraße](.github/screens/motel.png) |
| ![Obstkisten und Einkaufskörbe](.github/screens/produce.png) | ![Brotregal](.github/screens/bread.png) |
| ![Wagenrückgabe](.github/screens/carts.png) | ![Containerplatz](.github/screens/cargo.png) |

![Der Markt und seine Leuchtreklame im Regen](.github/screens/outside.png)

| Im Markt | Hinter dem Laden |
|---|---|
| ![Regale mit Verkaufsschildern](.github/screens/aisle.png) | ![Rolltor und Lieferungen](.github/screens/dock.png) |
| ![Wasserturm im Mondlicht](.github/screens/tower.png) | ![Nachtbus und Bahnstrecke](.github/screens/bus.png) |

### Licht und Reflexionen

![Mondlicht über dem Markt](.github/screens/moonlight.png)

Drücke **F11** oder öffne **Einstellungen → Grafik → Vollbild**. Die Auswahl wird für den nächsten Start gespeichert. **Alt+Enter** schaltet ebenfalls um.

Unter **Grafik → Hoch** laufen die Beleuchtung und der Nebel mit der höchsten Qualität. Die 3D-Ansicht nutzt dabei die eingestellte Renderauflösung ohne das alte Raster mit 504 Zeilen. Die Texturen im Markt behalten ihren abgenutzten Look. Für weniger leistungsstarke Geräte gibt es **Mittel** mit weniger Abtastungen und dem bisherigen Retro-Raster.

Reflexionen entstehen nur draußen auf regennassem Asphalt. Pro sichtbarem Punkt verfolgt der Shader einen reflektierten Strahl durch vereinfachte Formen der Fassade, Autos, Lampen und Figuren. Tropfen verzerren das Spiegelbild. Kleine Gegenstände und einzelne Schriftzeichen sind angenähert. Der trockene Parkplatz und die Fliesen im Laden bleiben matt. Spezielle Raytracing-Hardware ist dafür nicht erforderlich.

Dichte, vom Mond beleuchtete Nebelbänke ziehen auf Augenhöhe über den Parkplatz und die Straße. Auch nach dem Regen bleibt der Nebel draußen stehen. Im Laden bleibt der Blick auf die Kunden frei. Der Shader berücksichtigt den Schatten des Ladens und die Tiefe sichtbarer Oberflächen. Auf **Hoch** nutzt er 60 Abtastungen für den Außennebel und 32 für lokale Lichtkegel. Auf **Mittel** sind es 28 und 14. Bei eigenen Einstellungen lässt sich **Nebel** unabhängig von **Reflexionen** schalten.

| Regen | Trocken |
|---|---|
| ![Nasser Parkplatz](.github/screens/lot_rain.png) | ![Gleicher Blick ohne Regen](.github/screens/lot_dry.png) |

![Matte Fliesen im Laden](.github/screens/dry_tiles.png)

## Karte in Blender bearbeiten

Öffne [Nachtmarkt.blend](art_source/Nachtmarkt.blend) mit Blender 4.3.2 oder neuer. Die Sammlungen 01 bis 03 und 05 bis 09 enthalten die neuen Modelle. Sammlung 04 zeigt den bisherigen Markt mit seiner Umgebung und den Lichtquellen als statische Referenz. Sie lässt sich im Outliner ausblenden. Die Spielfiguren, Interaktionen, Kollisionen, der bewegte Himmel und die Wettereffekte laufen in Godot.

1. Speichere das Projekt im Ordner `art_source`. Wechsle in den Objektmodus und blende alle Kulissen ein, die ins Spiel sollen.
2. Öffne [export_details.py](art_source/export_details.py) im Texteditor von Blender und führe es aus. Es ersetzt `world/night.glb` durch die sichtbaren Meshes dieser Sammlungen. Der nächste Godot-Import übernimmt sie.
3. Passe nach dem Verschieben großer Objekte ihre Kollisionsrechtecke und Lampen in `world/shop.gd` unter `add_district_details()` an. Die neuen Objekte aus `art_source/props.py` nutzen zusätzlich die generierten Rechtecke in `world/fixtures.gd`. Die fünf Werte pro Zeile geben X, Z, Breite, Tiefe und Sichthöhe an. Beim Neuaufbau prüft Blender, ob sich diese Rechtecke überschneiden. Ein Meter entspricht einer Einheit. Die Positionen in Godot entsprechen Blender-X, Blender-Z und dem negativen Blender-Y.

Die Skripte `art_source/survey.gd` und `art_source/night.py` sind für einen vollständigen Neuaufbau der Ausgangsdatei vorgesehen. Ein Neuaufbau überschreibt manuelle Änderungen an der Blender-Datei und dem Export.

Nach dem Tutorial können Gestalten an sechs Orten erscheinen, etwa am Fenster, an der Decke oder im Lager auf Kamera 04. Ein direkter Blick von 0,37 Sekunden löst einen Jumpscare aus. Er kostet weder Geld noch Leben. Am Monitor kehrst du danach zum selben Kanal und zur bisherigen Nachtsicht zurück. Das kleine Monsterhündchen löst beim Näherkommen keinen Schreck mehr aus. Beim Screamer verdecken lautlose Störstreifen den Kopf im Kamerabild. Es gibt acht Schreckmodelle mit je vier Bewegungen. Der Anomalietyp bestimmt das Modell. Dieselbe Eingangsbewegung wird bei zwei aufeinanderfolgenden Kunden nicht wiederholt.

Die [Liste der 25 besonderen Anomalien](ANOMALIEN.md) verrät die Merkmale und Kamerakanäle. Im Spiel bleibt die Entscheidung bei dir.

## Die ersten Aufgaben

![Die Pfeilspur führt zum Lichtschalter.](.github/screens/opening.png)

Bei einem neuen Spiel stehen oben rechts die offenen Aufgaben. Die größte Zeile zeigt den aktuellen Schritt. Richte den Punkt auf das Ziel und drücke **E** oder klicke mit der linken Maustaste.

1. Schalte das Licht links neben Papas Zettel an. Nimm den Besen hinten neben den Kühlschränken und fege die drei großen Schlammflecken weg. Der Fortschritt wird nach jedem Fleck gespeichert. Lies danach Papas Zettel an der Rückwand.
2. Folge der Spur zurück hinter die Kasse. Der erste Kunde ist ein Mensch. Er legt Milch, Brot und Kaffee auf das Band.
3. Ziele auf einen Artikel. Die weiße Umrandung zeigt die Auswahl. Klicke oder drücke **E**, um ihn zu scannen. Die Reihenfolge ist frei. Mit dem letzten Artikel wird der Einkauf bezahlt.
4. Ab jetzt bist du auf dich gestellt. Du kannst dir Zeit nehmen. Die Kameras erreichst du am Monitor neben dem Band, die Uhr steht direkt an der Kasse. Kunden sprechen von selbst. Achte auf unmögliche Aussagen und beobachte den Hund.
5. Eine Anomalie hat genau ein unmögliches Merkmal. Sprich sie nicht an und scanne ihren Einkauf nicht. Wähle die Pistole in Fach 1, richte den Punkt an der Kasse auf die Anomalie und schieße mit Linksklick oder **E**. Auf den kurzen Schreckmoment folgt bei einem Treffer ein heller Bestätigungston.

Wenn du aus der Nähe mit der gezogenen Pistole auf den Kopf eines Kunden zielst, bleibt er stehen, zittert, schwitzt und protestiert. Menschen und Anomalien reagieren gleich. Sobald du wegzielst, beruhigt sich der Kunde wieder.

![Auf dem Kassenband ist das Brot weiß umrandet.](.github/screens/belt.png)

Beim Blick auf deinen Hund erscheint nur sein Name **Hapsi**. Klicke auf ihn, um dich um ihn zu kümmern. Futter und Wasser siehst du direkt in den Näpfen. Klicke auf einen leeren Napf oder drücke **E**, um ihn aufzufüllen. Futter kostet 12 €. Volle Näpfe öffnen kein Menü.

Ein Schuss auf einen Menschen kostet 3.200 €. Wer den letzten Artikel einer Anomalie scannt, verliert ein Leben. Nach drei verlorenen Leben endet der Durchlauf. Jumpscares lassen sich abmildern und separat leiser stellen. Der Bestätigungston läuft über die Effekte.

| Aktion | Taste |
|---|---|
| Gehen und umsehen | WASD und Maus |
| Sprint | Umschalt |
| Aktion am Fadenkreuz | E oder linke Maustaste |
| Pistole ziehen oder wegstecken | 1 oder Mausrad |
| Monitor oder Hund | Hinsehen und E drücken |
| Nachtsicht am Monitor | N |
| Pause | Esc |
| Vollbild oder Fenster | Alt + Eingabe |

### Fortschritt und frühere Spielstände

Der Laden bleibt durchgehend offen. Nach jedem Kunden geht es automatisch weiter. Nachrichten der Klinik kannst du im Pausenmenü lesen. Die Schwierigkeit wächst mit der Zahl der Kunden. Es gibt keine Umbauten oder Warenbestellungen mehr. Büro und Lager sind abgesperrt. Bei einer Million Euro verfügbarem Guthaben meldet sich die Klinik. Du kannst den Laden verlassen oder im Endlosmodus weiterspielen. Die Geschichte des Hundes bleibt offen.

Auch bei älteren Spielständen heißt dein Hund ab dem nächsten Laden **Hapsi**. Rasse, Halsband und Spielfortschritt bleiben erhalten.

Das Spiel speichert unter anderem nach jedem gescannten Artikel, jeder Entscheidung und beim Pausieren. Drei lokale Plätze und die separaten Einstellungen liegen in `user://`. Spielstände aus 0.1.0 setzen an der Kasse ohne Tutorial wieder ein. Auch Spielstände vom früheren Schichtende öffnen sich direkt im Laden. Guthaben, Leben, Kundenzahl und Story bleiben erhalten. Frühere Umbau- und Bestandsdaten entfallen. Für die Pfeilspur einen neuen Spielstand verwenden.

## Entwicklung und Tests

Öffne `project.godot` in Godot 4.7.2 Stable. Der Export erfordert das Windows-x64-Release-Template dieser Version. Mit Bash und Godot im Suchpfad kannst du die Tests und den Export ausführen.

```bash
godot --headless --import
bash scripts/test.sh
bash scripts/build.sh
```

Der [GitHub-Actions-Lauf für 0.9.15](https://github.com/weborrsite-ui/One-million-left/actions/runs/52596972186) prüft Engine und Exportvorlagen per SHA-512. Er führt die Tests aus, baut eine eigenständige EXE und startet diese unter Windows ohne Bildausgabe. Der Starttest wechselt auf Französisch, durchläuft die Personalisierung, wählt den Schäferhund, betritt den Laden, prüft den Spielstand und beendet das Spiel regulär. Das [Windows-Artefakt](https://github.com/weborrsite-ui/One-million-left/actions/runs/52596972186/artifacts/18177940478) bleibt 14 Tage verfügbar und erfordert bei GitHub eine Anmeldung. Für die EXE oben ist keine Anmeldung nötig.

4.627 Prüfungen decken unter anderem die Gesichtsmodelle, Lichtimpulse, den beweglichen Kiefer, den neuen Jumpscare-Ton, die Regenlautstärke, die Lautstärke der Schritte und Türen, die Angstreaktion, das durchgehende Spiel, alte Spielstände vom Schichtende, Regen, trockenes Pflaster, den matten Ladenboden, Nebel und Lichtkegel, die Kundenuntertitel bei gleichzeitigem Radiorauschen, die Anzeige an der Kasse, die drei Intro-Stimmen, das Anheben des Schlüsselbunds, Hapsis Weg zum Zettel, die Aufgabenliste, das Licht, das Fortsetzen beim Fegen, Maus und Tastatur, die drei Flaggen, die Hundeauswahl per Mausklick auf das animierte Modell, den Wiedereinstieg ins Intro, alle 125 Hinweis-IDs, sechs Kameras, 32 Schreckvarianten in voller und reduzierter Intensität, die Blickdauer, Sichtblockaden und die Rückkehr zur Nachtsicht, Audio, Spielstände, die weiße Kontur beim Scannen, die Tipps am Fadenkreuz, beide Näpfe und das Millionenziel ab. Bei zehn lokalen Durchgängen durch die Personalisierung blieben nach der Rückkehr ins Hauptmenü jeweils 973 aktive und null verwaiste Szenenknoten.

Die Wirtschaftssimulation rechnet mit 8 bis 13 Sekunden Beobachtung, 1,6 Sekunden pro Scan und 0,4 % Fehlalarmen bei Menschen. Bei 0,3 % übersehenen Anomalien erreichten 76 von 80 Läufen das Ziel. Die erfolgreichen Läufe dauerten im Mittel 9,08 Stunden bei 24,6 % Verkaufsanteil. Bei 1 % übersehenen Anomalien waren 36 von 80 Läufen erfolgreich. Die Werte hängen stark von Spieltempo und Fehlerquote ab. Die angestrebten 8 bis 10 Stunden müssen in echten Durchläufen überprüft werden.

Die Bilder zeigen die Beleuchtung in 0.9.10, das Intro in 0.9.4, den Schichtbeginn in 0.9.3 und weitere Szenen aus 0.8.0 unter Linux. Für 0.9.15 sind die Abläufe automatisiert geprüft. Eine Sicht- und Hörprobe der neuen Angriffe auf Windows steht noch aus. Längere Tests auf verschiedenen Windows-Grafikkarten und Messungen der Bildrate stehen aus. Die Kollisionen des Begleiters, Gesten und Laufwege sind vereinfacht. Eigene Spiegel- oder Schattenkategorien sind nicht enthalten.

## Herkunft und Lizenzen

Der Jumpscare-Ton in `assets/audio/jumpscare.ogg` stammt aus der bereitgestellten Datei „Jumpscare Sound Effect 008“ (Lk0T2GsvPLM). Die Berechtigung zur Veröffentlichung im Spiel und im Repository wurde vom Projektinhaber bestätigt. Die Stille am Anfang wurde entfernt und der Ton für Godot in Ogg Vorbis umgewandelt.

Die neun Kundengesichter in `assets/portraits.png` und die vier Jumpscare-Gesichter in `assets/nightmares.png` wurden mit OpenAI für dieses Spiel erzeugt. Das Kopfmodell und der Shader für Mimik und Schweiß entstehen direkt in Godot.

Die Musik und die 22 Geräuschdateien in `assets/audio/` wurden mit OpenAI Sound für das Spiel erzeugt, geschnitten, in der Lautstärke angepasst und nach Ogg Vorbis konvertiert. Der Regen enthält eine Überblendung für die Endlosschleife. Die drei wortlosen Intro-Stimmen entstanden per Formantsynthese mit dem eigenen Skript `art_source/murmurs.py` (NumPy, SciPy und FFmpeg). Die übrigen Effekte, darunter Schritte und Hundelaute, erzeugt Godot zur Laufzeit. Modelle, Materialshader, Animationen, Oberfläche und Symbol wurden für das Projekt erstellt.

Die Schriften [Anton](https://github.com/google/fonts/tree/main/ofl/anton) und [Barlow](https://github.com/google/fonts/tree/main/ofl/barlow) stammen aus Google Fonts und sind unter SIL Open Font License 1.1 eingebunden. Die Lizenztexte liegen in `assets/Anton-OFL.txt` und `assets/Barlow-OFL.txt`. [Godot](https://godotengine.org/license/) steht unter der MIT-Lizenz. Der Lizenztext liegt in `assets/Godot-LICENSE.txt`. Die [Hinweise zu Drittkomponenten von Godot](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt) gelten zusätzlich. Die Lizenzdateien der Schriften und der Engine sind im Spiel unter Mitwirkende aufrufbar.
