/* See LICENSE file for copyright and license details. */

/* 1. X11 Multimedia Keys Header Integration */
#include <X11/XF86keysym.h>

/* appearance */
static const unsigned int borderpx  = 1;        /* border pixel of windows */
static const unsigned int gappih    = 0;  /* inner gap, horizontal */
static const unsigned int gappiv    = 0;  /* inner gap, vertical */
static const unsigned int gappoh    = 0;  /* outer gap, horizontal */
static const unsigned int gappov    = 0;  /* outer gap, vertical */
static int smartgaps                = 1;   /* 1 = no outer gap with a single window */
static const unsigned int snap      = 32;       /* snap pixel */
static const int showbar            = 1;        /* 0 means no bar */
static const int topbar             = 1;        /* 0 means bottom bar */
static const char *fonts[]          = { "Lilex Nerd Font Propo Medium:size=12" };
static const char dmenufont[]       = "Lilex Nerd Font Propo Medium:size=12";
static const char col_gray1[]       = "#222222";
static const char col_gray2[]       = "#444444";
static const char col_gray3[]       = "#bbbbbb";
static const char col_gray4[]       = "#eeeeee";
static const char col_cyan[]        = "#005577";
// static const char col_in2[]         = "#262626";
// static const char col_in3[]         = "#E4E4E4";
// static const char col_acc[]         = "#9fe044";
// static const char *colors[][3]      = {
// 	/*               fg         bg         border   */
// 	[SchemeNorm] = { col_in3, col_in1, col_in2 },
// 	[SchemeSel]  = { col_in1, col_acc,  col_acc  },
// };
static const char col_in1[]       = "#13141f"; /* Deep hangar slate background */
static const char col_in2[]       = "#292e42"; /* Unfocused window border */
static const char col_in3[]       = "#dce4f2"; /* Lit white armor text */
static const char col_acc[]       = "#f5b82e"; /* V-Fin Gold active bar accent */

static const char *colors[][3]      = {
	/*               fg         bg         border   */
	[SchemeNorm] = { col_in3,   col_in1,   col_in2 },
	[SchemeSel]  = { col_in1,   col_acc,   col_acc },
};

/* tagging */
static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9" };

static const Rule rules[] = {
	/* xprop(1):
	 *	WM_CLASS(STRING) = instance, class
	 *	WM_NAME(STRING) = title
	 */
	/* class      instance    title       tags mask     isfloating   monitor */
	{ "Gimp",     NULL,       NULL,       0,            1,           -1 },
	{ "Firefox",  NULL,       NULL,       1 << 8,       0,           -1 },
	{ "helium",   NULL,       NULL,       1 << 1,       0,           -1 },
};

/* layout(s) */
static const float mfact     = 0.55; /* factor of master area size [0.05..0.95] */
static const int nmaster     = 1;    /* number of clients in master area */
static const int attachdirection = 3;  /* 0 master, 1 above, 2 aside, 3 below, 4 bottom, 5 top */
static const int resizehints = 1;    /* 1 means respect size hints in tiled resizals */
static const int lockfullscreen = 1; /* 1 will force focus on the fullscreen window */
static const int refreshrate = 120;  /* refresh rate (per second) for client move/resize */

#define FORCE_VSPLIT 1  /* nrowgrid: two clients always split vertically */
#include "vanitygaps.c"

static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "󰝘",        tile },    /* first entry is default */
	{ "",        NULL },    /* no layout function means floating behavior */
	{ "[M]",      monocle },
 	{ "",        spiral },
 	{ "[\\]",     dwindle },
};
/* key definitions */
/* Updated to Mod4Mask to use the Super/Windows key as your main modifier */
#define MODKEY Mod4Mask
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                       KEY,      view,           {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask,           KEY,      toggleview,     {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask,             KEY,      tag,            {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask|ShiftMask, KEY,      toggletag,      {.ui = 1 << TAG} },

/* helper for spawning shell commands in the pre dwm-5.0 fashion */
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }

/* commands */
static char dmenumon[2] = "0"; /* component of dmenucmd, manipulated in spawn() */
static const char *dmenucmd[] = { "dmenu_run", "-m", dmenumon, "-fn", dmenufont, "-nb", col_in1, "-nf", col_gray3, "-sb", col_acc, "-sf", col_in3, NULL };
static const char *termcmd[]   = { "st", NULL };
static const char *kittycmd[]  = { "kitty", NULL };   /* kitty stays next to st: GPU rendering, images */
static const char *steammenu[] = { "sh", "-c", "$HOME/.config/dwm/steam-menu.sh", NULL };
static const char *lockcmd[]   = { "slock", NULL };
/* change the volume, then tell slstatus to redraw (SIGUSR1): no restart, no flicker */
static const char *volup[]     = { "sh", "-c", "pamixer -i 5; pkill -USR1 -x slstatus", NULL };
static const char *voldown[]   = { "sh", "-c", "pamixer -d 5; pkill -USR1 -x slstatus", NULL };
static const char *volmute[]   = { "sh", "-c", "pamixer -t; pkill -USR1 -x slstatus", NULL };
static const char *brup[]      = { "brightnessctl", "set", "5%+", NULL };
static const char *brdown[]    = { "brightnessctl", "set", "5%-", NULL };
static const char *playpause[] = { "playerctl", "play-pause", NULL };
static const char *shotcmd[]   = { "sh", "-c", "maim -s | xclip -selection clipboard -t image/png", NULL };
/* Every command array MUST end with NULL, and each argument is its own
 * string: "rofi -show drun" as one string would look for a program with
 * that whole name and fail. */
static const char *roficmd[]   = { "rofi", "-show", "drun", NULL };
static const char *thunar[]    = { "thunar", NULL };
static const char *helium[]    = { "helium", NULL };
/* eww control panel: open it, or close it if it is already open */
static const char *panelcmd[]  = { "eww", "open", "--toggle", "controlpanel", NULL };

static const Key keys[] = {
	/* modifier                     key        function        argument */
	/* --- MY CUSTOM DESKTOP & HARDWARE BINDINGS --- */
	{ MODKEY|ControlMask,           XK_Return, spawn,          {.v = kittycmd } },
	{ MODKEY,                       XK_e, spawn,               {.v = thunar } },
	{ MODKEY,                       XK_p,      spawn,          {.v = panelcmd } },
	{ MODKEY,                       XK_b, spawn,               {.v = helium } },
	{ MODKEY|ShiftMask,             XK_l,      spawn,          {.v = lockcmd } },
	{ MODKEY,                       XK_g,      spawn,          {.v = steammenu } },
    { 0,                            XK_Print,  spawn,          {.v = shotcmd } },
	{ 0,                            XF86XK_AudioRaiseVolume,  spawn, {.v = volup } },
	{ 0,                            XF86XK_AudioLowerVolume,  spawn, {.v = voldown } },
	{ 0,                            XF86XK_AudioMute,         spawn, {.v = volmute } },
	{ 0,                            XF86XK_AudioPlay,         spawn, {.v = playpause } },
	{ 0,                            XF86XK_MonBrightnessUp,   spawn, {.v = brup } },
	{ 0,                            XF86XK_MonBrightnessDown, spawn, {.v = brdown } },

	/* --- DEFAULT DWM WINDOW MANAGER BINDINGS --- */
	{ MODKEY,                       XK_d,      spawn,          {.v = roficmd } },
	{ MODKEY|ShiftMask,             XK_r,      spawn,          {.v = dmenucmd } },
	{ MODKEY,                       XK_Return, spawn,          {.v = kittycmd } },
	{ MODKEY,                       XK_t,      togglebar,      {0} },
	{ MODKEY,                       XK_j,      focusstack,     {.i = +1 } },
	{ MODKEY,                       XK_k,      focusstack,     {.i = -1 } },
	{ MODKEY,                       XK_i,      incnmaster,     {.i = +1 } },
	{ MODKEY|ShiftMask,             XK_d,      incnmaster,     {.i = -1 } },
	{ MODKEY,                       XK_h,      setmfact,       {.f = -0.05} },
	{ MODKEY,                       XK_l,      setmfact,       {.f = +0.05} },
	{ MODKEY,                       XK_z,      zoom,           {0} },
	{ MODKEY,                       XK_Tab,    view,           {0} },
	{ MODKEY,                       XK_q,      killclient,     {0} },
	{ MODKEY,                       XK_c,      setlayout,      {.v = &layouts[0]} },
	{ MODKEY,                       XK_f,      setlayout,      {.v = &layouts[1]} },
	{ MODKEY,                       XK_m,      setlayout,      {.v = &layouts[2]} },
    { MODKEY,                       XK_s,      setlayout,      {.v = &layouts[3]} },
   	{ MODKEY|ShiftMask,             XK_s,      setlayout,      {.v = &layouts[4]} },
	{ MODKEY,                       XK_space,  setlayout,      {0} },
	{ MODKEY|ShiftMask,             XK_space,  togglefloating, {0} },
	{ MODKEY,                       XK_0,      view,           {.ui = ~0 } },
	{ MODKEY|ShiftMask,             XK_0,      tag,            {.ui = ~0 } },
	{ MODKEY,                       XK_comma,  focusmon,       {.i = -1 } },
	{ MODKEY,                       XK_period, focusmon,       {.i = +1 } },
	{ MODKEY|ShiftMask,             XK_comma,  tagmon,         {.i = -1 } },
	{ MODKEY|ShiftMask,             XK_period, tagmon,         {.i = +1 } },
	TAGKEYS(                        XK_1,                      0)
	TAGKEYS(                        XK_2,                      1)
	TAGKEYS(                        XK_3,                      2)
	TAGKEYS(                        XK_4,                      3)
	TAGKEYS(                        XK_5,                      4)
	TAGKEYS(                        XK_6,                      5)
	TAGKEYS(                        XK_7,                      6)
	TAGKEYS(                        XK_8,                      7)
	TAGKEYS(                        XK_9,                      8)
	{ MODKEY|ShiftMask,             XK_q,      quit,           {0} },
	{ MODKEY|ControlMask|ShiftMask, XK_q,      quit,           {1} },

	/* --- VANITYGAPS: Super+Alt+key. u = all gaps, i = inner, o = outer;
	 * add Shift to shrink. 0 toggles gaps, Shift+0 resets them. --- */
	{ MODKEY|Mod1Mask,              XK_u,      incrgaps,       {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_u,      incrgaps,       {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_i,      incrigaps,      {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_i,      incrigaps,      {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_o,      incrogaps,      {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_o,      incrogaps,      {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_0,      togglegaps,     {0} },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_0,      defaultgaps,    {0} },
};

/* button definitions */
/* click can be ClkTagBar, ClkLtSymbol, ClkStatusText, ClkWinTitle, ClkClientWin, or ClkRootWin */
static const Button buttons[] = {
	/* click                event mask      button          function        argument */
	{ ClkLtSymbol,          0,              Button1,        setlayout,      {0} },
	{ ClkLtSymbol,          0,              Button3,        setlayout,      {.v = &layouts[2]} },
	{ ClkWinTitle,          0,              Button2,        zoom,           {0} },
	{ ClkStatusText,        0,              Button1,        spawn,          {.v = panelcmd } },
	{ ClkStatusText,        0,              Button2,        spawn,          {.v = termcmd } },
	{ ClkClientWin,         MODKEY,         Button1,        movemouse,      {0} },
	{ ClkClientWin,         MODKEY,         Button2,        togglefloating, {0} },
	{ ClkClientWin,         MODKEY,         Button3,        resizemouse,    {0} },
	{ ClkTagBar,            0,              Button1,        view,           {0} },
	{ ClkTagBar,            0,              Button3,        toggleview,     {0} },
	{ ClkTagBar,            MODKEY,         Button1,        tag,            {0} },
	{ ClkTagBar,            MODKEY,         Button3,        toggletag,      {0} },
};
