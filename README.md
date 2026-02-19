# Sarah's Recovery — A San Francisco Story
### A Godot 4 Side-Scrolling Platformer

A personal, emotional side-scrolling platformer that tells the true story of Sarah's injury in San Francisco and her recovery journey. Pain is not just a story beat — it is a core game mechanic that directly affects how Sarah moves through every level.

---

## The Story

| Chapter | Location | Pain Level |
|---------|----------|------------|
| Prologue | Johns Hopkins — doctors, tests, warnings | 4/10 |
| Chapter 1 | The Adjusted Flight | 5/10 |
| Chapter 2 | The Drive to California — getting sick in the car | 7/10 |
| Chapter 3 | Napa Valley — one photo, one night at Golden Haven Spa | 6/10 |
| Chapter 4 | Sunday Morning — 10/10 pain, barely able to walk | 10/10 |
| Chapter 5 | Calistoga Emergency Room — treatment begins | 10→6/10 |
| Epilogue | Recovery — the long, hopeful road back | 4→1/10 |

---

## The Pain Mechanic

Sarah's pain level (0–10) is displayed in the top-left HUD and directly controls her movement:

| Pain | Walk Speed | Jump | Feeling |
|------|-----------|------|---------|
| 0–3  | 100% | 100% | Normal |
| 4–5  | 70%  | 75%  | Noticeable discomfort |
| 6–7  | 40%  | 45%  | Significant limitation |
| 8–9  | 18%  | 20%  | Severe restriction |
| 10   | 6%   | ✗    | Barely a shuffle — no jumping |

Chapter 4 (Sunday Morning) begins at pain 10. Moving Sarah across even a simple room is a challenge — intentionally.

---

## Controls

| Key | Action |
|-----|--------|
| `A` / `←` | Move left |
| `D` / `→` | Move right |
| `Space` / `↑` | Jump (disabled at pain 10) |
| `S` / `↓` | Lie down (Chapter 2 car mechanic — reduces pain after 3.5s) |
| `E` | Interact with objects and characters |
| `Z` / `Enter` | Advance dialogue |

---

## How to Run

1. **Install Godot 4.2+** from [godotengine.org](https://godotengine.org)
2. Open Godot → **Import Project** → select this folder
3. Press **F5** or click **Run** to play

The game starts at the main menu. Use the chapter-select buttons (Ch.0–Ch.6) to jump directly to any chapter during development.

---

## Project Structure

```
sarahs-recovery/
├── project.godot              ← Godot 4 project config + input map
├── data/
│   └── story.json             ← ALL story content: dialogue, level geometry, triggers
├── scripts/
│   ├── autoloads/
│   │   ├── GameManager.gd     ← Pain level, chapter state, movement multipliers
│   │   └── DialogueManager.gd ← Dialogue queue and display control
│   ├── Player.gd              ← Movement: speed/jump reduced by pain
│   ├── Level.gd               ← Generic level scene (all chapters use this)
│   ├── LevelBuilder.gd        ← Autoload: builds platforms/triggers from story.json
│   ├── DialogueBox.gd         ← Typewriter text UI
│   ├── PainMeter.gd           ← HUD pain bar + label
│   ├── InteractableTrigger.gd ← Zone-based event triggers
│   └── MainMenu.gd            ← Title screen + chapter select
└── scenes/
    ├── Main.tscn              ← Title screen
    ├── Level.tscn             ← Shared level scene (all 7 chapters load this)
    ├── Player.tscn            ← Sarah character
    └── UI/
        ├── HUD.tscn           ← In-game HUD (pain meter + controls hint)
        ├── DialogueBox.tscn   ← Story dialogue overlay
        └── InteractableTrigger.tscn
```

---

## Adding Content

All story content lives in `data/story.json`. To change dialogue, add a chapter, or rearrange platforms — edit only the JSON. The game reads it at runtime.

**Adding a dialogue line:**
```json
"chapter_2": {
  "dialogues": {
    "opening": [
      { "speaker": "Sarah", "text": "Your new line here." }
    ]
  }
}
```

**Adding a platform:**
```json
"platforms": [
  { "x": 500, "y": 480, "w": 200, "h": 24 }
]
```

**Adding a trigger:**
```json
"triggers": [
  {
    "x": 600, "y": 430, "w": 80, "h": 140,
    "type": "dialogue", "id": "your_dialogue_id",
    "label": "[E] Talk", "auto": false, "one_shot": true
  }
]
```

Trigger types: `dialogue` | `quick_text` | `pain_change` | `chapter_end`

---

## Next Steps (Art & Polish)

- Replace `ColorRect` player body with sprite sheets (walk, limp, crawl animations)
- Add background art for each chapter (hospital, airport, California highway, Napa, hotel room, ER)
- Add ambient audio: hospital hum, car road noise, birdsong in recovery chapter
- Add a save/load system to remember chapter progress
- Export for Web (HTML5) to share easily

---

*Made with love. This game is dedicated to Sarah.*
