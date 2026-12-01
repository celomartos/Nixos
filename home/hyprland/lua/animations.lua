hl.config({
	animations = {
		enabled = true,
	},
})

--------------------
---- CURVES ----
--------------------

hl.curve("md3_decel", {
	type = "bezier",
	points = {
		{ 0.05, 0.7 },
		{ 0.1, 1.0 },
	},
})

hl.curve("quick", {
	type = "bezier",
	points = {
		{ 0.15, 0.0 },
		{ 0.1, 1.0 },
	},
})

hl.curve("easeOutQuint", {
	type = "bezier",
	points = {
		{ 0.23, 1.0 },
		{ 0.32, 1.0 },
	},
})

--------------------
---- SPRING ----
--------------------

hl.curve("easy", {
	type = "spring",
	mass = 1,
	stiffness = 300,
	damping = 22,
})

--------------------
---- WINDOWS ----
--------------------

hl.animation({
	leaf = "windows",
	enabled = true,
	speed = 2.0,
	bezier = "md3_decel",
	style = "popin 92%",
})

--------------------
---- FADE ----
--------------------

hl.animation({
	leaf = "fade",
	enabled = true,
	speed = 2.0,
	bezier = "quick",
})

--------------------
---- WORKSPACES ----
--------------------

hl.animation({
	leaf = "workspaces",
	enabled = true,
	speed = 2.0,
	spring = "easy",
	style = "slidefade 10%",
})

--------------------
---- LAYERS ----
--------------------

hl.animation({
	leaf = "layers",
	enabled = true,
	speed = 2.2,
	bezier = "easeOutQuint",
	style = "popin 96%",
})

--------------------
---- FADE LAYERS ----
--------------------

hl.animation({
	leaf = "fadeLayers",
	enabled = true,
	speed = 2.2,
	bezier = "quick",
})
