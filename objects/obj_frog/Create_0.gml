/// A bush frog: it hides in its bush (only its eyes peep out) and leaps out at snakes that come
/// near, then sits about a while and hops back. Out of the bush it can be beaten (stomp, tongue,
/// boost). It loves mosquitoes: any that come near, it snaps up with its tongue. So lead the
/// mosquitoes chasing you past a frog's bush!
/// Frames: sitting, leaping, snapping (mouth open), hiding (eyes only). is_harmless() only uses
/// image_index, so online both PCs agree.
event_inherited();
hw = 14;
hh = 14;
points = 400;
image_speed = 0;
state = "hide";         // hide | leap | sit | home | snap
timer = 30;
home_x = x;
snack = noone;
tries = 0;
is_harmless = function() { return floor(image_index) == 3; };
