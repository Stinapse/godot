# MaxHero

**Versione 3D** con modelli reali (pacchetto KayKit Adventurers, licenza CC0
— uso libero anche commerciale, nessun obbligo di credito). Il ranger elfico
del corridoio/arena precedente è stato sostituito dal modello 3D animato
"Ranger" con arco agganciato alla mano. I mob (in attesa di modelli di
mostri dedicati) riusano altri personaggi del pacchetto tinti di rosso.

**Importante — questa è una prima integrazione, non un prodotto finito.**
Non ho un editor Godot qui per vedere il render reale, quindi la prima
apertura sul tuo PC servirà a scoprire cosa va sistemato (scala dei modelli,
posizione della camera, eventuale texture dell'arco non collegata). Aprilo,
dimmi cosa vedi — anche solo uno screenshot — e continuiamo a rifinire da lì.

## Cosa aspettarsi onestamente

Un vero titolo "tripla A" richiede team di artisti/animatori/sound designer
e budget multimilionari — cose che non posso replicare da una chat. Quello
che ho fatto qui è un salto di qualità reale: da forme geometriche disegnate
a mano a modelli 3D veri con animazioni, che è la base corretta su cui
costruire uno stile grafico curato.

## Controlli

- **Basso a sinistra**: joystick virtuale — non è disegnato finché non tocchi
  lo schermo lì, poi compare centrato dove hai messo il dito. Trascina per
  muoverti (la distanza dal centro determina anche la velocità)
- **Basso a destra**: cerchio grande **ATK** al centro (attacco base,
  cooldown brevissimo, spammabile) con 3 cerchi piccoli disposti intorno —
  **Rapido**, **Pesante**, **Speciale** (danno + piccola cura). Ogni skill
  funziona solo se sei abbastanza vicino al mob

## Come aprire il progetto

1. Scarica e installa **Godot 4.3+** (gratuito): https://godotengine.org/download
2. Apri Godot, scegli "Import", seleziona la cartella `MaxHero` e il file `project.godot`
3. Premi F5 (o il tasto Play in alto a destra) per avviare il gioco.
   Il primo avvio sarà più lento: Godot deve importare i modelli 3D (.glb/.fbx)

## Struttura del progetto

- `scenes/World3D.tscn` — scena principale 3D (luce, telecamera, livello, UI overlay)
- `scripts/World.gd` — tutta la logica di gioco (corridoio, arena, combattimento, livelli, drop, boss)
- `scripts/Player3D.gd` — carica il modello del ranger, unisce le librerie di animazioni esterne, aggancia l'arco
- `scripts/Mob3D.gd` — carica un modello casuale come nemico, tinto di rosso
- `assets/characters/` — modelli KayKit (Ranger, Barbarian, Knight, Rogue)
- `assets/animations/` — librerie di animazioni condivise dal rig KayKit (Idle, Walk, Run, Hit, Death, Throw, ecc.)
- `assets/weapons/` — arco del ranger
- `scenes/Main.tscn` + script 2D (`HeroView.gd`, `MobView.gd`, `BackgroundView.gd`) — **versione precedente in 2D**, lasciata nel progetto come riferimento/fallback, non più usata come scena principale

## Prossimi miglioramenti sensati

- Sostituire i nemici "riciclati" con modelli di mostri veri (es. altri pacchetti CC0 di Kay Lousberg o Kenney)
- Verificare/aggiustare in editor la scala e l'aggancio dell'arco alla mano
- Aggiungere animazione di attacco più specifica se disponibile in altri pacchetti KayKit
- Illuminazione e materiali più ricercati (attualmente luce base + cielo procedurale)
- Suoni (nessun asset audio incluso finora)

## Come esportare per Android

1. In Godot: Progetto → Impostazioni di esportazione → Aggiungi → Android
2. Serve installare separatamente: Android SDK, Java JDK, e configurare i
   percorsi in Editor → Impostazioni Editor → Export → Android
   (Godot ti guida con un pulsante "Installa modello di esportazione" al primo utilizzo)
3. Per pubblicare sul Play Store serve inoltre:
   - Un account sviluppatore Google Play (25$ una tantum)
   - Firmare la build con un keystore (Godot può generarne uno per i test,
     ma per la pubblicazione finale ne serve uno di release)

Guida ufficiale aggiornata: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html

## Come esportare per iOS

1. In Godot: Progetto → Impostazioni di esportazione → Aggiungi → iOS
2. **Richiede un Mac con Xcode installato** — è un requisito di Apple, non
   aggirabile, indipendentemente dallo strumento di sviluppo usato
3. Serve inoltre un account Apple Developer (99$/anno) per pubblicare sull'App Store

Guida ufficiale aggiornata: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html
