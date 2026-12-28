# SNAGMAN

A side-scrolling platformer made with [GameMaker](https://gamemaker.io), a tribute to the 90s PC platformers (*Jazz Jackrabbit 2* above all), with a hangman twist. Each level hides the letters of a secret word: grab the right ones to open the exit door, and every wrong letter is a miss. A boss guards each exit and holds one letter of the word.

Two snakes to play: **Peto** (green) glides on its spinning tail and rockets upward; **Sockee** (red) double-jumps and dashes ahead. Play alone, two on one PC with a split screen, or **online** with a friend.

It grew out of [snake_hangman](https://github.com/spyrostrimis/snake_hangman) (v5 "Jungle Jam" and v6); its history from v6 on comes with it.

## Running it

Open `snake_hangman5.yyp` in GameMaker, or from the command line with [GM-CLI](https://www.npmjs.com/package/@gamemaker/gm-cli):

```bash
npx @gamemaker/gm-cli run
```

### The music

Our own tunes, made for SNAGMAN by Can, are in the repository as Ogg Vorbis files (included files in the project root):

- `mus_forest.ogg`, `mus_caverns.ogg`, `mus_beach.ogg`, `mus_abyss.ogg` ("Abyssal Drift", the underwater levels 10-12), `mus_volcano.ogg`, `mus_swamps.ogg`: one per area of three levels. `area_music()` in `obj_game` picks them.
- `mus_boss.ogg`: every boss fight. `mus_menu.ogg`: the title menu. `mus_clear.ogg`: level clear and the victory screen.

The old `music_01.ogg` … `music_09.ogg` (the JJ20 album) are no longer used; `.gitignore` still keeps any copies out of commits.

## Playing

| | Move | Jump | Tongue | Roll (hold) | Boost | Parry |
|---|---|---|---|---|---|---|
| Player 1 (also alone and online; top in split screen) | Arrows or A D, Down or S | Z, Space, Up or W | X or J | Shift | C | Left Ctrl |
| Player 2 (bottom in split screen) | Num 4 Num 6, Num 5 down | Num 8 | Num 1 | Num 2 | Num 3 | Num 0 |
| Gamepad | Stick / D-pad | A | X | RB / LB / Y | B | RT / LT |

**Parry**: the snake swings its tail round its head as a shield: 0.1 s to swing round (not safe yet), then the shield is up for 0.3 s (then a 0.5 s wait before the next one): it's for meeting an attack just as it lands. If the shield blocked something, the snake stays safe 0.2 s more after it drops, to get clear. The tail covers the side the snake faces, and the longer the snake (every right letter it eats adds a piece of body), the further round it reaches, until a long snake is covered all the way round. Hits from where the tail covers do no harm: a creature or boss that touched it is pushed back a little (a charging boss can't run on through it), and a projectile turns round and flies back the way it came, just as fast, and hurts any creature or boss it hits. While parrying the snake holds still (on the ground it stops, in the air it hangs there) and can't attack. In the air it can parry only once, and after that it can't glide or double jump either, until it lands.

These are the defaults. In **Options > Keyboard / controller, keys**, each tab (player 1, who is also the one player alone and online, and player 2) chooses whether that player **plays with the keyboard or a controller**, and every key or controller button can be changed there. A player never reads the other device: on a controller the keys don't move it, and on the keyboard controllers don't. On a controller the left stick always moves too, and Start pauses. Alone, any controller plugged in plays; with both players on controllers, player 1 gets the first and player 2 the second.

The title menu: **1 PLAYER** (pick Peto or Sockee), **2 PLAYERS** (Local split screen, or Online), **WORDS** (the words unlocked so far), **OPTIONS**, **ABOUT** (the credits) and **QUIT GAME**. Arrows choose, Enter confirms, Esc goes back; M mutes and unmutes the sound anywhere (the music carries on where it was), and **Alt+Enter** switches full screen on and off anywhere. Online, the host picks a snake in the room and the friend gets the other one. In a game: P pauses, N (in the pause menu) skips the level.

**Options** has the music and sound-effect volumes, the key bindings, full screen, and a few developer options for testing (start at any level, starting lives, no damage, show FPS, show collision boxes). They're saved in `settings.ini` in the game's save folder (`%LOCALAPPDATA%\snake_hangman5`). On Windows, Alt doesn't open the window's own menu (Alt+Space, with Space being Jump): GameMaker can't turn that off, so `snag_window.dll` does it (source and build line in `native/snag_window.c`).

Every 10 gems a snake collects give it an **extra life**.

The two snakes share one bar of misses: **5 wrong letters** per level.

There are 120 secret words in four groups (easy, medium, hard, expert), and later levels use harder ones. A word you've found is **unlocked**: it's listed under **WORDS** in the title menu and doesn't come up again until all of them are unlocked (online, words either player has unlocked are skipped). Unlocked words are saved in `words.ini`, next to `settings.ini`; delete the file to start over. The words are in `scripts/scr_word_rules`.

Long words (7 letters or more) get some help: the wrong letters are spread out along the level, with three in a row only now and then, and after three wrong letters in a row the other wrong ones **fade** and can't be picked up until a right one is eaten. With shorter words the letters are simply shuffled, but the level hides fewer wrong ones: at most 4 for words of up to 5 letters (not enough to fill the miss bar), at most 5 for words of 6.

### SNUG-ATTACK (two players)

A super move for when you play together, split screen or online: **Sockee** catches, **Peto** is the ball.

1. **Sockee** presses **Roll + Tongue** (Shift + X). A quick tap is a call: a "SNUG!" bubble over his head on both screens, so Peto knows. Held, Sockee curls up into a C on the spot, ready to catch, for up to 5 seconds.
2. **Peto** rolls (hold **Roll**) towards Sockee. When the ball rolls into the C, Sockee snugs it for a moment and flings it back the way it came.
3. Peto stays a ball: **whatever it hits is knocked out** (skeletons too) and a **boss takes a huge hit** (a third of its health bar); the ball bounces off it. It's the only thing fast enough to smash **speed blocks** (dark blocks with orange arrows), and it smashes cracked blocks too.

The numbers (5 seconds, fling, damage) are at the top of `scripts/scr_snug`.

### THE SLINGSHOT (two players)

The second super move: **Peto** is the bow, **Sockee** the arrow.

1. **Peto** presses **Roll + Tongue** (Shift + X). A quick tap is a call: a "SLING!" bubble over his head on both screens, so Sockee knows. Held, Peto rears up into a bow on the spot, his tongue as the string, for up to 5 seconds. It first aims back towards Sockee: the arrow is shot back the way it came in. **Up / Down** (Jump / Down) raise and lower the aim; **Left / Right** flip the bow round to shoot that way.
2. **Sockee** rolls (hold **Roll**) into Peto: the ball rolls into the string (from either side) and sits there as the arrow. Both super moves use the same keys: the one who holds still holds **Roll + Tongue**, the one who's thrown just rolls in.
3. The longer Peto keeps holding, the further it's drawn: the **SLINGSHOT** meter at the bottom fills through **three levels**. When Peto lets go, Sockee flies like an arrow: level 1 is one hit, level 2 two hits (as much as SNUG-ATTACK), level 3 three hits.
4. The arrow knocks out every creature it touches, skeletons too, and bounces off a boss. Unlike SNUG-ATTACK's ball it only hurts creatures: it doesn't break cracked walls or crates.

The numbers (5 seconds, the levels, damage) are at the top of `scripts/scr_sling`.

### Combo spots, and a partner when you play alone

Some places need a combo move: a **super gem** (worth 10 gems, so an extra life too) on a ledge high in the sky in level 2 (THE SLINGSHOT), a super gem behind speed blocks in level 5 (SNUG-ATTACK), the **switch** for the log gate in level 9 (SNUG-ATTACK: "THE PATH IS BLOCKED!") the bombard on the pirate ship in level 9 (THE SLINGSHOT), and in level 13 the high ledge halfway up the volcano (THE SLINGSHOT gets Sockee up; he pulls the switch there, which drops a zigzag of logs for Peto to climb up). A glowing mark on the ground shows where, with arrows the way the move throws.

Playing alone, the other snake comes in a **crate under a parachute** (red for Sockee, green for Peto) when you get near the mark. Touch the crate to open it: your partner pops out and tells you what to do ("HOLD RUN AND WAIT FOR ME!", "ROLL INTO ME!"...), then plays its half. When the partner is the one thrown, your keys rest and the camera follows it while it grabs the gem or pulls the switch (what it collects is yours). When the job's done, it says goodbye and goes. (`scripts/scr_buddy`)

### Snake Egg (two players)

When a snake runs out of lives while its friend is still playing, it comes back in a **giant shiny egg** in its own colour (green for Peto, red for Sockee), floating down under a parachute to where it last stood safely; meanwhile its screen follows the friend. The friend is told, and a small arrow at the edge of their screen points to the egg. **One hit** (tongue, stomp, boost or a fast roll) hatches it: the shell cracks, the top lifts off, the snake's head peeks out and it jumps out with **one life**. If both snakes are out, it's game over.

Fire (a dragon's breath, an imp's fireball, a drop of lava) can **scorch** an egg: it goes black and smokes, but nothing worse happens. The snake inside hatches as usual, just a bit smoky, and wears a firefighter's helmet for the rest of the level.

### CHRISTMAS TIME (every December)

From 1 December to 6 January the title screen is decorated and its menu has **CHRISTMAS TIME**: two players on one PC or online, who play **WINTER WONDERLAND** (together) or the **HISS-MAS GAMES** (against each other; see below). Winter Wonderland is a level about four times the usual size (750 tiles wide, 30 screens), with Christmas hats and a secret *phrase* instead of a word. The level also has a secret place, with a boss, a present and a doorway back. It has no letters in it, so it's never needed to win. (Hint: a chimney with an ice lid breaks if you land on it rolled up.)

- **The sleigh:** the level starts on a hill. The sleigh only goes down the snow slide with both snakes on it (a snake that is alone in the game can go by itself). Jump hops off.
- **The snowball cannons:** Tongue climbs on, Left / Right / Up / Down aim, hold Tongue and let go to fire, Roll or Boost climbs off. The three Proud Wyverns bat some snowballs back (Parry sends them up again) and dodge others; one that is hit drops its ornament and flies off. The tree needs 5 ornaments, so hit the wyverns right above it.
- **The Great Bell** is there instead of a door. When the tree has its ornaments it rings, the reindeer's shield breaks, and **DREADNOSE**, who holds the last letter, wakes up. With the phrase found, ring the bell to finish.

- **The pages:** CHRISTMAS TIME (this PC or online) > *online only:* the online page, to host a room or join one > PICK YOUR SNAKES (who plays which snake, keyboard or controller, CHANGE KEYS) > WHERE TO? (Winter Wonderland or the Hiss-mas Games) > the cards of the games. Esc goes back one page, but from WHERE TO? to the main menu (online, that leaves the room). They are listed at `xmas_page` in `scr_xmas`.
- **Online:** once both PCs are linked, both players see these pages. The host chooses the snakes and the game and goes from page to page; each player sets their own controls, and either one's Esc on the cards goes back for both. After a game they are back on the page it was chosen on. (2 PLAYERS > ONLINE has the usual room: there the host can choose a Christmas game with Up / Down too.) Both players need the same version of the game. If it isn't Christmas on the friend's PC, it arrives there with the host's game.
- **The switch** is `XMAS_MODE` at the top of `scripts/scr_xmas/scr_xmas.gml`: `"auto"` (by this PC's date), `"on"` or `"off"`.
- **The phrases** are in `xmas_phrases()` in the same script. They never touch the word list, the WORDS page or the unlocked words.
- Everything is in the **Christmas** folder of the Asset Browser, `scr_xmas`, `scr_xmas_net` (the online part), `scr_xmas_games`, `scr_xmas_race`, `scr_xmas_race_net`, `scr_xmas_word`, `scr_xmas_word_net`, `scr_xmas_snow`, `scr_xmas_snow_net`, `scr_xmas_gods`, `scr_xmas_gods_net` and `scr_xmas_skate` (the Hiss-mas Games) and `mus_xmas.ogg`; `obj_game` and `obj_player` only have a few `xmas_...` calls (listed at the top of `scr_xmas`). The level is the room `rm_winter_wonderland`: edit it in the Room Editor like the others.
- The pictures are drawn by `art_src/make_xmas_art.py` and the music is made by `art_src/make_xmas_music.py`.

#### HISS-MAS GAMES

Mini-games where Peto and Sockee play against each other, each with its own card (a wrapped present on a card is an event still to come). Every win counts for the cup until the game is closed. Up / Down on the cards' page chooses who plays with the keyboard and who with a controller (the same setting as in Options).

- **DOWNHILL HISS**, a snowboard race of about a minute, seen from above with the screen split left and right, in Winter Wonderland's night. Left / Right turn, Down tucks (faster, but turns less), Jump hops over logs and rocks, and Parry swings the tail up and down into the snow: it brakes by a fifth and throws snow behind, which covers the other snake's view for half a second if it hits (every 2 seconds at most). In the air off a ramp, Jump does a trick: land it for a boost, land in the middle of it and you fall. Going through a pair of red flags turns them green and gives a boost. Steering into the other snake throws it into a sharp turn, without control for half a second: away from you if you hit its front, towards you if you hit its back. Nothing happens to the one that hits. On a controller: stick or D-pad to turn and tuck, A to jump, X for the present, RT / LT for the tail, Start pauses and Back quits from the pause; if a controller comes unplugged the race waits for it.
- **Presents** are used with Tongue; a new one takes the place of the one you have. A snowball chases the other snake if it's within 50 m (jump at the right moment to dodge it), a gust gives speed, and a blizzard goes straight down or up the slope to the other snake and slows it to 40% for 3 seconds (steer out of its way). The snake behind gets the gust more often.
- The slope is different every time. Its parts are built in `part()` in `scripts/scr_xmas_race/scr_xmas_race.gml`, and its speeds and length are at the top of that script.
- **DOWNHILL HISS online:** choose PLAY ONLINE WITH A FRIEND and host a room or join one; the host goes on to the Hiss-mas Games and starts its card with Enter. Each player sees their own snake on the whole screen, both on the same slope, and plays with player 1's keys. A pause stops both games, and T chats (the race goes on). Each snake's time counts from its own GO, so a slow connection costs nobody the race. After it the host's Enter races again, and Esc (either player) goes back to the cards.
- Its online part is `scripts/scr_xmas_race_net/scr_xmas_race_net.gml`: each PC moves its own snake and decides what hits it; the host decides who bumps into whom, and who won. **After changing the slope or the speeds, raise `NET_VERSION` (in `scr_net`) and `XRACE_VERSION` (at the top of that script) together**, as both copies must have the same slopes. What these games have in common online is at the end of `scr_xmas_net`.
- **LETTER HISS-TERIA**, a word contest on one screen of platforms, like Bubble Bobble. Both snakes look for the same hidden Christmas word, and each fills its own copy of it, down its side of the screen; the first to fill it wins. Only two or three letters are there at once, usually one that both need, and they go again after 10 seconds. Take them with the body or the tongue, as in the levels; once one snake has a letter it's gone for both, so taking one the other still needs holds it up. Wrong letters, and ones you have already, cost nothing. Left / Right move, Jump jumps, Down + Jump drops through a platform; both snakes move alike here (no glide, double jump, roll or boost).
- **Level 1, Mango's Vines:** Mango the monkey, in his Santa hat, climbs the fir vines on both sides and swings along the wooden beam under the roof. He throws snow-honey at the snakes in turn: one that is hit is stuck for 2 seconds, or less if it taps Jump. He shows it before he throws, so there is time to get out of its way.
- **Level 2, The Holiday Hive**, is a honeycomb of platforms, as big as level 1. **Winter-bees** come in by the two gaps in the roof, wander about and leave again, never more than three at once. A snake they touch, even from above, goes back to where it started (it keeps its letters); the tongue knocks one out, and another can come later. The **magic mushroom**, which only the tongue picks, makes a snake fast for 7 seconds.
- **Level 3, The Gingerbread House**, is a quarter bigger (1000 x 562). The house is in the middle, closed but for a door on each side, which a jump from the lowest platform reaches. **The vowels only come in the flower inside it** (a notice shows that before the start); the other letters come outside. A hive hangs from its ceiling, and up to four bees come out of it, one after another: one is always inside, the others fly about outside, and they stay until they're knocked out. The **pepper-mushroom**, which only the tongue picks, doubles the tongue for 12 seconds: then it reaches the flower from a door.
- **Level 4, The Nightmare Before Hissmas**, is Halloween at Christmas, in chocolate, half as big again (1200 x 675): a crooked tree under a big moon. The letters are in **pumpkins**, up to three at once, which only the tongue opens. A treat is a letter, for whoever takes it first. A trick (its face flickers green now and then; never the first pumpkin, nor two running) is a **ghost** that chases the snake for 8 seconds: its touch swaps that snake's left and right for 4 seconds, and the tongue gets rid of it. A **chocolate river** runs under the tree: falling in sends a snake back to its start, and so does the striped **worm** that shoots up beside the tree's root, after the chocolate has bubbled there for a second. The pepper-mushroom grows here too, and a notice explains the pumpkins before the start.
- **The last level, The Frosty Garden** (level 5), is half as big again (1200 x 675, zoomed out to fit), around a big tulip whose stem and cup are solid, with up to five bees; the magic mushroom and the pepper-mushroom take turns there. The letters are inside winter flowers: one shakes and glows when it's about to open, then shows its letter for 12 seconds, and shuts again, sooner if the letter is taken. Next time it can have any letter.
- **The Queen Bee**, in the garden, hunts the snakes, flies straight through platforms and blocks, can't be knocked out, and rears back for a moment before a quick sting. Once she has stung a snake (or after 25 seconds) she leaves. She comes twice: when a snake has a third of the word and when one has two thirds, but after 30 seconds, and 40 seconds after her first visit, at the latest.
- **Enemies can't go through things**, in any level, except the Queen Bee: bees and ghosts fly around platforms, blocks and the roof, through any passage they fit in. Mango's vines and beam, and the worm, have nothing in their way. His snow-honey flies through platforms.
- **LETTER HISS-TERIA online:** choose PLAY ONLINE WITH A FRIEND and host a room or join one; the host goes on to the Hiss-mas Games; on its card Enter starts with level 1 and the keys 1 to 5 with that level. Everybody plays with player 1's keys. Both snakes are named YOU and FRIEND, a pause stops both games, and T chats. After a contest the host's Enter goes on, and Esc (either player) goes back to the cards; after the last level both see the Wordsolver Champion first. Each PC moves its own snake and the host does the rest, so if both take the same letter at the same moment, the host decides who was first.
- The online part is `scripts/scr_xmas_word_net/scr_xmas_word_net.gml`. **After changing the levels, raise `NET_VERSION` (in `scr_net`) and `XWORD_VERSION` (at the top of that script) together**, as both copies must have the same levels: the room then tells the host that a friend's copy is too old. Something new that moves or can be taken needs its part there too (its first lines say how).
- After a contest, Enter goes on to the next level. After the last one the snake that won the most levels is the **Wordsolver Champion**, and then it's back to the cards. (With as many each, which can only happen if they started with a later level, the last level decides.) On the cards' page, Enter starts with level 1, and the keys 1 to 5 start with that level.
- The levels, with their zoom, platforms, flowers, bees and words, are in `xmas_word_levels()` in `scripts/scr_xmas_word/scr_xmas_word.gml`; the times and speeds are at the top of that script. (A new level also needs `levels` raised on its card in `xmas_events()`.)
- **BEST SERVED COLD**, a snowball duel on one screen with a net in the middle, like tennis. Behind each snake a basket goes up and down a mast, from just over the snake's head to as high as a jump gets. Every snowball in it turns its ring from upright towards flat, shakes the crate of snow on the rail above and cracks the plank under it. The sixth one breaks the plank: the crate's doors open and bury the snake up to its Christmas hat.
- **Serving:** hold Tongue and the tail tosses up a snowball, let go and the tail hits it. The later, the harder: at once it only gets into the net, at its hardest it flies over the basket, and after about a second it's too late and falls down. Left / Right turn the aim meanwhile (towards the net is flatter), and dots show the way it would fly. There's no new snowball before the last one has landed. Serving works on the ground only: in the air Tongue does nothing, and a jump while the ball is up lets it fall, as a parry does.
- **Defending:** both snakes jump once, and higher for as long as Jump is held (as high as Sockee's double jump); letting go starts the fall. A snowball that hits a snake doesn't reach the basket, but that snake is snow-blind for 5 seconds: snow covers its side of the screen, all but the basket, and it can't serve, only run, jump and parry. Every other hit meanwhile adds a second. Parry breaks a snowball from any side and does no harm to the snake; it doesn't send it back.
- Its numbers (snowballs to fill a basket, speeds, times) are at the top of `scripts/scr_xmas_snow/scr_xmas_snow.gml`.
- **BEST SERVED COLD online:** choose PLAY ONLINE WITH A FRIEND and host a room or join one; the host goes on to the Hiss-mas Games and starts its card with Enter. Both players see the same screen, the host on the left, and play with player 1's keys. The snow of a snow-blind snake covers only its own player's screen: the friend still sees it, with snow in its face. A pause stops both games, and T chats (the duel goes on). After it the host's Enter is a rematch, and Esc (either player) goes back to the cards.
- Its online part is `scripts/scr_xmas_snow_net/scr_xmas_snow_net.gml`: each PC moves its own snake, a snowball flies the same way on both, and the PC it was served at decides whether it was parried, hit the snake or got into the basket; the host says who won. **After changing speeds, sizes or times, raise `NET_VERSION` (in `scr_net`) and `XSNOW_VERSION` (at the top of that script) together**, as both copies must have the same ones.
- **GODS REST YE MERRY**, a temple heist on one screen, each snake on its own side of a tall column. Four gods' heads (Frost, Holly, Yule and Night) go round the column, and up and down it: one looks at each snake, one at the players, and one is hidden behind. Each has a gem on its forehead. The tongue (shorter than in LETTER HISS-TERIA, and it rests a moment before it can shoot out again) on the gem of a god that **sleeps** (eyes shut, Zzz) makes a small diamond jump out; if it's awake, or only half (yawning), a little magic shield stops the tongue. A **!** shows that it's about to wake. The first snake with five diamonds on its Christmas tree wins, and the other one's ledge breaks off.
- **The turns:** the column turns a quarter every 9 seconds, always the same way (it shakes first). Only a god that looks at a snake can sleep: the one in front is always awake, and so is every god when it comes to a snake. The heads go up and down faster with every diamond won.
- **The diamonds** always land on one of that snake's platforms, whichever, and never on the ledge with the tree. They can only be taken there, not in the air, with the body or the tongue. They're gone after 7 seconds. If the platform goes first, the diamond falls: it breaks on what it lands on, or is lost in the chasm.
- **The sack:** each snake has a sack on its back, like Santa's, and every diamond it takes goes in there, as many as there are. Only at home, in the snake's own corner, do they go onto its Christmas tree, one after another, and only there they count. A snake that falls into the chasm, or is hit by what a furious god does, loses all that's in its sack (the ones on the tree are safe).
- **The platforms:** the stage is as big as the chocolate level of LETTER HISS-TERIA. At first there is a floor and the two gods at the sides sleep; during 3, 2, 1 it falls into the chasm, which wakes them, and a second later the game starts. Only the ledge with the tree in each corner stays, and a snake that falls comes back there. The other platforms, two to five tiles wide, come and go (they shake before they fall), each side has its own, and nobody knows where, how wide or for how long. Gold ones glide sideways or up and down; cracked ice breaks under a snake. Each can be reached from another one, and if there's no way to the column, the next ones make it. The only one that leads there stays up to 5 seconds longer, until there's another way.
- **The gods' magic:** a god that is awake breathes a snowflake, holly, an ember or a star at its snake now and then, and soon if its shield was poked. It does no harm but blows the snake away from the column. Its gem glows first.
- **Parry** as in the levels: the tail is a shield in a half circle before the snake, which holds still meanwhile. What comes from behind still hits it, so it must look at the magic (holding Left or Right while pressing Parry turns it). It's no use against what a furious god does. The magic flies to the other snake, and turns after it. If that one parries it too, it's gone.
- **Robbed gods:** a god whose gem was hit wakes up with its gem glowing, breathes its magic at that snake after a second, and every other time (by chance) gets furious and lets loose 3.5 seconds after the hit. It doesn't sleep again before the column turns (which waits for it), so there's one diamond at most each time a god comes round.
- **Furious gods:** besides those that were robbed, one god in 6 gets furious by itself, each time one comes to a snake. It does this once at most before the column turns, and stays awake afterwards. Frost makes the platforms slippery and drops icicles, Holly sends up thorny vines out of the chasm, Yule sends beams of fire out of the sky onto two platforms (the one under the snake first; a thin ray shows where), which then burn for 4 seconds, and Night puts out the light and throws stars. A snake hit by an icicle, a vine, a beam, a burning platform or a star dies: it comes back on its ledge, but all that's in its sack is lost. None of it can be parried.
- **Treats:** both snakes get the same one at the same time, for the body or the tongue. The pepper-mushroom makes the tongue almost three times as long for 12 seconds; the reindeer cookie gives the high jump of BEST SERVED COLD (hold Jump) and antlers for 11 seconds. Dying ends both.
- Its numbers are at the top of `scripts/scr_xmas_gods/scr_xmas_gods.gml`.
- **GODS REST YE MERRY online:** choose PLAY ONLINE WITH A FRIEND and host a room or join one; the host goes on to the Hiss-mas Games and starts its card with Enter. Both players see the same screen, the host on the left, and play with player 1's keys. A pause stops both games, and T chats (the heist goes on). After it the host's Enter is a rematch, and Esc (either player) goes back to the cards.
- Its online part is `scripts/scr_xmas_gods_net/scr_xmas_gods_net.gml`: each PC runs its own side of the column (its snake, platforms, diamonds, treats, vines and the magic after its snake), and the host runs the gods and says who won. What a player saw counts: a tongue that hit a sleeping god on its own screen gets the diamond. **After changing the rules or numbers, raise `NET_VERSION` (in `scr_net`) and `XGODS_VERSION` (at the top of that script) together**, as both copies must have the same ones.
- **ROCKIN' AROUND THE HISS-MAS TREE**, an ice-skating race on one screen: 8 laps of a rink, with penguin families in the stands. The first over the line wins. It has two rinks so far (keys 1 and 2 on its card, or after a race; Enter goes on to the next one), and is for two players on one PC only.
- **Rink 1, The Neighbourhood Rink**, at dusk, goes round the snowman its children made, with a few penguin families watching.
- **Rink 2, The Winter Fair**, at night, is a bit bigger (12%), seen from a bit farther away, with more families, a third place with thin ice, and a **carousel** in the middle that throws huge Christmas balls. It spins faster before it does: one ball at a time at first, three towards the end. A shadow in a ring shows where each comes down, and about every other one is aimed at a snake's way. A ball that hits a snake in the air knocks it down. One that has landed lies there for 7 seconds: jump over it, or it breaks and slows the snake down.
- **Skating:** the snakes skate by themselves, anticlockwise, and follow the rink. Left steers to the middle (the shorter way round), Right to the outside, and in the bends the ice carries them outwards. Down tucks: faster, but it turns less. A snake close behind the other one is a bit faster, out of the wind, and so is one that is far behind.
- **The edges:** the race is between the two red lines. Beyond them the ice is dusted with snow, which slows a snake to less than half, and then come the boards: a snake that hits them faster than 80% of the top speed (as with cocoa) falls, and a slower one comes almost to a halt. In five places snow has buried the railing and pours down onto the ice, up to the red line: whoever gets into that is stuck in it headfirst, at any speed. Tapping Jump gets a snake up, or out, sooner.
- **Thin ice:** in two round places the ice cracks under the first snake that crosses it, and breaks right behind that one. For the rest of the race it is a hole into the lake: go round it or jump over it, or fall in.
- **Bumping:** steer into the other snake, and the one that comes in faster sends the other one sliding: off the track, into the boards, a pile or a hole.
- **The tongue** is short: right behind the other snake, almost touching it, it shoots out, winds round its tail, swings it round behind, and drags it along tail first until Tongue is let go (about 2 seconds at most). Both are slower meanwhile. A jump at the right moment dodges it, and seven taps of Jump tear loose.
- **On the ice:** the penguins throw hot cocoa, a burst of speed: any part of the body takes it, and so does the tongue (a shadow shows where a mug will land). In the fourth lap (the fifth on rink 2) a penguin comes in through the gate with a small ice machine, which gets away from him at once and runs amok, with him after it, until it finds the gate again. A bump into it hurts, but the ice behind it is fast.
- Its speeds and times are at the top of `scripts/scr_xmas_skate/scr_xmas_skate.gml`, and its rinks (laps, how many penguin families, how often cocoa is thrown, the machine, the carousel's balls, the piles and the thin ice, and how big it is) in `xmas_skate_levels()` there. The rink's shape is also in the `RINK_` numbers and `rink_at` in `art_src/make_xmas_art.py`, which draws the pictures: change both together.
- **A new event:** add its card to `xmas_events()` in `scripts/scr_xmas_games/scr_xmas_games.gml`.

### Online

Press **O**. One player hosts (**H**) and gets a 5-character room code (copied to the clipboard); the other joins (**J**) and types it. The two games find each other through public STUN servers and a few seconds of messages on [ntfy.sh](https://ntfy.sh), then talk directly over UDP: no server to run, no port forwarding. Once connected, the host picks the snakes and presses Enter.

Pausing (P / Esc) online pauses both games: the friend sees who paused ("Wait! Sockee has paused his game!"). Only the one who paused can carry on; Q leaves the online game.

**Chat:** press **T** (in the room or during a game) to talk to your friend; Enter sends, Esc closes. While the box is up your snake stands still (the game doesn't pause). Emojis: **Tab** opens a grid of 24, and shortcuts turn into emojis as you type: `:)` `:D` `xD` `;)` `:P` `:O` `:|` `:(` `:'(` `>:(` `<3` `</3` `(y)` `(n)` `(*)`. Emojis from Windows' own panel (Win + .) work too when they match one of ours. English, Turkish and Greek letters all show. Nothing is saved: the last 5 lines fade after 8 seconds and are gone when you disconnect.

Two computers in the same home find each other over the home network (the first time, a Mac asks whether the game may use the local network: allow it). If the two copies are different versions, the room says whose is older; `NET_VERSION` in `scr_net` is raised when online play changes.

If the code can't connect (both players behind CGNAT), install [Tailscale](https://tailscale.com) on both PCs, and join with **I** (join by IP) using the host's Tailscale address and the room code.

How it is built: `scripts/scr_net` and `objects/obj_net` make the connection; the online game itself (the host runs the world, each PC its own snake) is in `objects/obj_game/Create_0.gml` under "Online game".

### Developer notes (F3)

Spotted a bug or had an idea while playing? Press **F3** anywhere (menus, a game, online), type, and press Enter. Each note becomes one line in `notes.txt` with the time, the level, the mode and where your snake is (in pixels and tiles), plus a screenshot taken the moment you pressed F3 (Tab turns it off; Esc cancels and throws it away). Playing alone or two on one PC, the game pauses while you write. Online it carries on: your friend sees "Wait up! Peto is taking a note", and your snake waits frozen and can't be hurt until you're done.

The notes and screenshots (`notes_shots/`) stay on your own PC, in the game's save folder (`%LOCALAPPDATA%\snake_hangman5`), never in the repository. **Options > Developer > Notes key F3**: Left / Right turns the key off, Enter opens the folder.

### Tuning the ember flowers and the blue lights (in GameMaker)

- **Trigger zones:** in the Room Editor (`rm_fields`, `rm_swamp`), layer **Markers**: each flower and each flock of lights has its own yellow `obj_zone_trigger`. Drag it or stretch it. (Each belongs to the creature nearest its middle. A creature without one uses a zone of the usual size.)
- **Collision boxes:** in the Sprite Editor, **Collision Mask** (Mode: Manual), of `spr_eflower` (the flower), `spr_pollen` (each grain) and `spr_blue_light` (each single light).
- **Timing, speed, amounts:** the Settings at the top of the Create event of `obj_eflower` and `obj_fireflies`. For one creature only, put the setting in its Creation Code in the Room Editor, e.g. `anger_time = 60;`.

## Working on it together

- `git pull` before you start; commit small steps; `git push` when it works.
- Split the work by area, so you aren't both editing the same `.gml` file at once.
- Adding a resource (object, sprite, script) changes `snake_hangman5.yyp`: pull just before, push soon after.
- Check `git status` before committing: GameMaker sometimes re-saves files you didn't touch.
- Share playable builds as GitHub Releases, not in git.
- Project notes for Claude Code (and how to edit GameMaker files safely) are in `CLAUDE.md`.

## Credits

- Game, art and code: Spyros Trimis, Can Dereli and Claude. All characters, levels and art are original; the art is drawn in code (`art_src/make_art.js`, SVG rendered with sharp).
- Music: original tunes by Can Dereli, made for SNAGMAN.
- Text uses Comic Sans MS, already on Windows; no fonts are bundled. The chat's letters (with Turkish and Greek) are baked from Windows' Arial Bold into `spr_text_font` by `art_src/make_text_font.js`; the chat's emojis are drawn in `art_src/make_art.js`.
