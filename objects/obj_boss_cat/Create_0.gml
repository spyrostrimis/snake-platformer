/// Wild Whiskers: a fierce wild calico cat with lynx ear tufts, fangs and claws out.
/// She prowls, crouches and pounces in long arcs, hisses and dashes claws-first,
/// and coughs up spiky hairballs. Crashing into a wall leaves her dizzy.
/// Special attack, Fur Storm: every time she is hit her fur bristles, she sprays a fan of
/// hairballs into the air and pounces back. (Like every boss, she's safe for a while after a
/// hit: a snake coming down on her again goes through her, and her Fur Storm still hurts.)
event_inherited();
boss_name = "WILD WHISKERS";
hw = 30;
hh = 22;
hp_max = 10;
hp = hp_max;
attack_states = ["fury", "crouch", "pounce", "hiss", "dash", "cough"];   // special moves: they hurt even in its safe time
points = 10000;
state = "prowl";
timer = 70;
pounces = 0;    // pounces left in a row (more when angry)
throws = 0;
was_airborne = false;
last_hp = hp;   // to notice each new hit and answer it with the Fur Storm
