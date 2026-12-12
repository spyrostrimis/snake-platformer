/// An ember flower of Emberbloom Fields: a lovely pink flower, swaying, smiling, quite harmless
/// to brush past... until a snake comes close. Then she goes red in the face, her petals
/// bristle, and she slaps it away with a leaf (hard). Angry she can be beaten: a stomp, the
/// tongue (it reaches further than her slap) or a boost. Calm, nothing touches her.
/// Frames: swaying (two), angry, slapping (the art faces right). is_harmless() and the slap
/// only use image_index, so online both PCs agree.
event_inherited();
hw = 14;
hh = 26;                // (her middle: the spawn puts her roots on the floor, 26 below)
points = 400;
image_speed = 0;
state = "calm";         // calm | angry | slap | cool
timer = 0;
slap_t = 0;             // (every PC) frames she's shown slapping: the first few hit
sway = random(100);
is_harmless = function() { return floor(image_index) <= 1; };
