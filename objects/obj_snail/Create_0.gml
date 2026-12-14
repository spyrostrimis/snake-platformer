/// A swamp snail: it crawls along (towards a snake it sees), and when a snake comes close, even
/// jumping in from above, out come its spikes, all round its shell and flat out ahead and
/// behind. Spiky, nothing touches it: a stomp, a boost or the tongue just hurts the snake. But
/// the tongue reaches further than its sensing: lash it from a distance, while its spikes are in.
/// Frames: crawling (two), spikes out. spiky_now() only uses image_index, so online both PCs agree.
event_inherited();
hw = 16;
hh = 12;
points = 450;
image_speed = 0;
crawl = irandom(40);
spike_t = 0;
spiky_now = function() { return floor(image_index) == 2; };
