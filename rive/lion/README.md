# Lion mascot (`lion.riv`)

A friendly young lion guide for children aged 3-7. Authored in RML with the
Rive CLI, so `scene.rml` is the editable source. Run `rive push` (after
`rive login`) to open it in the Rive Editor, or `rive lion --publish` to write
`build/lion.riv`.

Artboard `Lion`, 500 x 600, transparent background, origin of the character
on the ground at (250, 540).

## State machine `LionController`

| Input | Type | Effect |
|---|---|---|
| `isHappy` | Boolean | Bouncing, big open smile, bright eyes, pumping arms, fast tail wag. |
| `isSad` | Boolean | Lowered head, drooping ears, frown, eyes down, limp arms, drooping tail. |
| `isThinking` | Boolean | Looks up, right hand to chin, one eyebrow raised. |
| `isTalking` | Boolean | Speaking mouth shapes (closed, wide, O, smile, big) on top of any mood. |
| `celebrate` | Trigger | One-shot: crouch, two jumps, both arms up, confetti and stars. |
| `wave` | Trigger | One-shot: right arm up, forearm waves, open smile. |

Mood priority when several booleans are true: **sad > thinking > happy**.
Everything returns to `idle` on its own: set the booleans back to `false` and
the lion eases back; `celebrate` and `wave` finish and release by themselves.
Firing `celebrate` during a `wave` interrupts it; `wave` during `celebrate`
is ignored.

## Layers (they run together; a later layer overrides an earlier one only on
the properties it keys)

| # | Layer | Plays |
|---|---|---|
| 1 | `Idle` | `idle` loop: breathing, head drift, ear twitches, occasional tail flick. Keys the neutral pose of everything, so nothing sticks after a mood ends. |
| 2 | `Mood` | `happy`, `sad`, `thinking` (loops) or nothing. |
| 3 | `Action` | `wave`, `celebrate` (one-shots) or nothing. |
| 4 | `Eyes` | `blink` loop (single and occasional double blink). Eyelids are keyed only here. |
| 5 | `Talk` | `talking` loop or nothing. Keys only the mouth. |

Animations: `idle`, `happy`, `sad`, `thinking`, `wave`, `celebrate`,
`talking`, plus the helpers `blink` and `none` (an empty clip).

## Rig

| Part | Rig |
|---|---|
| Body | `Body` node: breathing (scaleY) and jump (y). |
| Head | `Head` node pivoting on the neck; contains mane, ears, face, muzzle, nose, eyes, eyelids, eyebrows, mouths. |
| Mane | `Mane` node: one shape of 15 overlapping ellipses with a radial gradient, plus highlights. |
| Ears | `Ear L` / `Ear R`, pivoting at their base so they droop. |
| Eyes | Sclera, then `Gaze` node (iris, pupil, highlights) that looks around; `Shine L/R` brighten on happy; `Lid L/R` grow down from the top of each eye. |
| Eyebrows | `Brow L` / `Brow R`. |
| Mouth | Six shapes (`Mouth Neutral/Smile/Big/Sad/O/Wide`) cross-faded by opacity. |
| Arms | Two bones each (`Arm L/R Upper`, `Arm L/R Fore`), sleeve on the upper bone, forearm + woven cuff on the fore bone, `Hand L/R` node at the tip. |
| Legs, feet | `Leg L` / `Leg R` nodes (hip pivot); feet are children, so they squash with the legs. |
| Tail | Three bones (`Tail Root/Mid/Tip`) skinning one path, with a tuft attached to the tip. |
| Backpack | Blue pack with yellow star, pocket and straps. |
| Outfit | White tunic with green/yellow/red woven bands at chest and hem and on the cuffs. |
| Effects | `Fx` node (confetti + stars), invisible except in `celebrate`. |

All art is simple vector shapes (about 90 shapes, no images), so the file is a
few KB and cheap to draw on mobile.

## Flutter

`lib/features/mascot/lion_mascot.dart`:

```dart
final lion = LionMascotController();

// somewhere in build():
LionMascot(controller: lion, size: 260);

// later:
lion.mood = LionMood.happy;     // after a correct answer
lion.celebrate();               // for a completed round
lion.wave();                    // greeting
lion.talking = true;            // while a voice line plays
lion.mood = LionMood.neutral;   // back to idle
```

Add the asset to `pubspec.yaml` once `lion.riv` exists:

```yaml
flutter:
  assets:
    - assets/rive/lion.riv
```

Under the hood it is the current Rive Flutter API (`rive: ^0.14`):

```dart
final file = await File.asset('assets/rive/lion.riv', riveFactory: Factory.flutter);
final controller = RiveWidgetController(
  file,
  stateMachineSelector: StateMachineSelector.byName('LionController'),
);
controller.stateMachine.boolean('isHappy')?.value = true;
controller.stateMachine.trigger('wave')?.fire();
// ... RiveWidget(controller: controller, fit: Fit.contain)
```

## Authoring notes

- Edit `scene.rml` directly; do not generate it with a script.
- `rive lion --verify` then `rive inspect lion --summary` after every edit.
- Rive marks Boolean/Trigger inputs as deprecated in favour of data binding;
  they are used here because they are the requested contract and still work.
