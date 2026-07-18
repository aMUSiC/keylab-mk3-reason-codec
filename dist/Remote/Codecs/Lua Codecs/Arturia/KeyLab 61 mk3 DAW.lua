-- ===== BEGIN 00_Header.lua =====
--[[
	Surface:	Arturia KeyLab mk3 - DAW
	Developer:	Sotiris "aMUSiC" Varotsis
	Version:	1.0
	Date:		2026/04/09
]]
-- ===== END 00_Header.lua =====

-- ===== BEGIN 10_State.lua =====
-- Runtime-only mutable codec state.
-- Host-mirrored values live in STATE.state / STATE.sent, while UI/session state
-- such as focus, popups, pages, and bank selection lives alongside them here.
STATE = {
    idx = {},
    state = {},
    sent = {},
    local_led_state = {},
    local_led_sent = {},

    bank_offset = 0,
    focused_strip = 1,

    screen_dirty = false,
    soft_buttons_dirty = false,

    popup_visible = false,
    popup_expires_at = 0,
    popup_line1 = "",
    popup_line2 = "",
    popup_mode = "text",
    popup_hw_value = 0,

    selected_channel = 1,
    selected_track_name = "",
    context_mode = "transport", -- transport | master | mixer | device

    selected_device = "",
    device_page = 1,
    mixer_page = "fader", -- fader | sends | eq | dynamics | input

    bank_hint_until = 0,
    target_mode = "",
    deferred_soft_action = nil,
    deferred_soft_context = nil,
    last_popup_input_ms = 0,
    
}
-- ===== END 10_State.lua =====

-- ===== BEGIN 11_Icons.lua =====
local ICON = {
	ARTURIA_LOGO_BIG = 0x00,
	CIRCLE_GUITAR = 0x01,
	CIRCLE_TRUMPET = 0x02,
	CIRCLE_DRUMS = 0x03,
	CIRCLE_SYNTH = 0x04,
	CIRCLE_KEYS = 0x05,
	CIRCLE_CONTROLLER = 0x06,
	CIRCLE_ORGAN = 0x07,
	CIRCLE_WAVEFORM = 0x08,
	CIRCLE_PIANO = 0x09,
	CIRCLE_PADS = 0x0A,
	CIRCLE_LOUDSPEAKER = 0x0B,
	CIRCLE_VIOLIN = 0x0C,
	CIRCLE_ADD = 0x0D,
	CIRCLE_MICROPHONE = 0x0E,
	CIRCLE_USER = 0x0F,
	AL_ARP_2600 = 0x10,
	AL_ACID = 0x11,
	LAYERS = 0x12, -- layers
	I_1 = 0x13,
	I_2 = 0x14,
	I_3 = 0x15,
	I_4 = 0x16,
	I_5 = 0x17,
	AL_B3 = 0x18, -- B3 V
	AL_BUCHLA_EASEL = 0x19, -- Buchla Easel V
	AL_FAIRLIGHT_CMI = 0x1A, -- CMI V (Fairlight)
	AL_YAMAHA_CP70 = 0x1B, -- Yamaha CP70
	AL_YAMAXA_CS80 = 0x1C, -- CS80 V
	AL_CASIO_CZ1 = 0x1D, -- CZ V
	AL_CLAVINET = 0x1E, -- CLAVINET V
	AL_YAMAHA_DX7 = 0x1F, -- DX7 V
	AL_EMULATOR_II = 0x20, -- Emulator II V
	AL_FARFISA = 0x21, -- Farfisa
	AL_JUN6 = 0x22, -- JUN-6 V
	AL_JUP8 = 0x23, -- JUP-8 V
	AL_MS20 = 0x24, -- MS20 V
	AL_MATRIX12 = 0x25, -- Matrix-12 V
	AL_MELLOTRON = 0x26, -- Mellotron V
	AL_MINI = 0x27, -- Mini V
	AL_MINIFREAK = 0x28, -- MiniFreak
	AL_MINIBRUTE = 0x29, -- MiniBrute
	AL_MODULAR = 0x2A, -- Modular
	AL_OB_XA = 0x2B, -- OB-Xa
	AL_GRAND_PIANO = 0x2C, -- Grand Piano
	AL_PIGMENTS = 0x2D, -- Pigments
	AL_PROPHET = 0x2E, -- Prophet 5
	AL_PROPHET_VS = 0x2F, -- Prophet VS
	AL_UNKNOWN = 0x30, -- Some Synth
	AL_OBERHEIM_SEM = 0x31, -- Oberheim SEM
	WAVEFORM = 0x32, -- Waveform Graphic
	AL_SQ80 = 0x33, -- Ensoniq SQ80
	AL_SOLINA = 0x34, -- Solina
	AL_STAGE_73 = 0x35, -- Stage 73
	AL_SYNCLAVIER = 0x36, -- Synclavier
	AL_SYNTHI = 0x37, -- Synthi
	AL_VOX = 0x38, -- Vox Continental
	AL_VOCODER = 0x39, -- Vocoder
	I_WURLI = 0x3A, -- Wurli
	ARTURIA_LOGO = 0x3B,
	ABLETON = 0x3C,
	CROSSFADE = 0x3D,
	FADE_IN = 0x3E,
	ARTURIA_LOGO_SMALL = 0x3F,
	MATRIX = 0x40,
	PLAYLIST = 0x41,
	GEAR = 0x42,
	FADERS = 0x43,
	CUBASE = 0x44,
	DAW = 0x45,
	FL_STUDIO = 0x47,
	REASON = 0x48,
	LOGIC = 0x49,
	METRONOME = 0x4A,
	MIDI = 0x4B,
	PADS = 0x4C,
	PENCIL = 0x4D,
	UNDO = 0x4F,
	OCTAVE_DOWN = 0x51,
	OCTAVE_RESET = 0x52,
	OCTAVE_UP = 0x53,
	TRASH = 0x54,
	USER = 0x55,
	PIANO_UPRIGHT = 0x56,
	ALP_PIGMENTS = 0x57,
	ALP_SYNTH = 0x58,
	ALP_1 = 0x59,
}

local SMALL_ICON = {
	BROWSE_ARROW = 0x01,
	BROWSE_ARROW_DOWN = 0x02,
	BROWSE_ARROW_LEFT = 0x03,
	BROWSE_ARROW_RIGHT = 0x04,
	ARM_AUDIO = 0x05,
	ARM_MIDI = 0x06,
	GUI_FL = 0x08,
	GUI = 0x09,
	MUTE = 0x0A,
	OPEN = 0x0B,
	OPEN_ALT = 0x0C,
	SOLO = 0x0D,
	STOP_ALT = 0x0E,
	CHECK_BIG = 0x0F,
	DELETE = 0x10,
	HEART = 0x11,
	HEART_LIKED = 0x12,
	MIXER = 0x13,
	SEARCH = 0x14,
	SEARCH_ON = 0x15
}
-- ===== END 11_Icons.lua =====

-- ===== BEGIN 12_Colors.lua =====
local COLOR = {
	WHITE = {0x7F, 0x7F, 0x7F},
	WHITE_DIM = {0x0D, 0x0D, 0x0D},
	GREEN = {0x00, 0x7F, 0x00},
	GREEN_DIM = {0x00, 0x0D, 0x00},
	RED = {0x7F, 0x00, 0x00},
	RED_DIM = {0x0D, 0x00, 0x00},
	BLUE = {0x00, 0x00, 0x7F},
	BLUE_DIM = {0x00, 0x00, 0x0D},	
	AMBER = {0x7F, 0x7F, 0x00},
	AMBER_DIM = {0x0D, 0x0D, 0x00},
	ORANGE = {0x7F, 0x40, 0x00},
	ORANGE_DIM = {0x0D, 0x06, 0x00},
	BLACK = {0x00, 0x00, 0x00}
}
-- ===== END 12_Colors.lua =====

-- ===== BEGIN 13_Leds.lua =====
local LED = {
	HOLD = 0x00,
	CHORD = 0x01,
	SCALE = 0x02,
	ARP = 0x03,
	TAP = 0x04,
	RECORD = 0x05,
	PLAY = 0x06,
	STOP = 0x07,
	LOOP = 0x08,
	REW = 0x09,
	FFWD = 0x0A,
	METRONOME = 0x0B,
	REDO = 0x0C,
	UNDO = 0x0D,
	QUANTIZE = 0x0E,
	SAVE = 0x0F
}
-- ===== END 13_Leds.lua =====

-- ===== BEGIN 19_ConfigAndConstants.lua =====
local POPUP_DURATION_MS = 1500
local POPUP_ICON = ICON.FADERS
local BOOT_ICON = ICON.REASON
local BOOT_LINE_1 = "Reason"
local BOOT_LINE_2 = "Connected"
local DISCONNECT_LINE = "Disconnected"

-- Maps physical touch CC numbers to their corresponding strip index.
local TOUCH_CC_TO_STRIP = {
	[0x1C] = 1,
	[0x1D] = 2,
	[0x1E] = 3,
	[0x1F] = 4,
	[0x21] = 5,
	[0x22] = 6,
	[0x23] = 7,
	[0x24] = 8,
	[0x25] = 9,
	[0x08] = 1,
	[0x09] = 2,
	[0x0A] = 3,
	[0x0B] = 4,
	[0x0C] = 5,
	[0x0D] = 6,
	[0x0E] = 7,
	[0x0F] = 8,
	[0x26] = 9
}

-- Maps physical fader CC numbers to strip indices.
local FADER_CC_TO_STRIP = {
	[0x69] = 1,
	[0x6A] = 2,
	[0x6B] = 3,
	[0x6C] = 4,
	[0x6D] = 5,
	[0x6E] = 6,
	[0x6F] = 7,
	[0x70] = 8,
	[0x71] = 9
}

-- Maps physical encoder CC numbers to strip indices.
local ENCODER_CC_TO_STRIP = {
	[0x5B] = 1,
	[0x5C] = 2,
	[0x5E] = 3,
	[0x5F] = 4,
	[0x60] = 5,
	[0x61] = 6,
	[0x66] = 7,
	[0x67] = 8,
	[0x68] = 9
}

local CTX_STYLE = {
	TEXT_BLACK_BG = 0x04,
	TEXT_TINT_BG  = 0x06,
	ICON_BLACK_BG = 0x0A,
	ICON_ACTIVE   = 0x0B
}

local CTX_BUTTON = {
	BOTTOM_1 = 0x01,
	BOTTOM_2 = 0x02,
	BOTTOM_3 = 0x03,
	BOTTOM_4 = 0x04,
	TOP_1 = 0x05,
	TOP_2 = 0x06,
	TOP_3 = 0x07,
	TOP_4 = 0x08,
	CLEAR_ALL = 0x09
}

local SOFT_BUTTON_CC_TO_ID = {
	[0x2D] = CTX_BUTTON.TOP_1,
	[0x2E] = CTX_BUTTON.TOP_2,
	[0x2F] = CTX_BUTTON.TOP_3,
	[0x30] = CTX_BUTTON.TOP_4,
	[0x31] = CTX_BUTTON.BOTTOM_1,
	[0x32] = CTX_BUTTON.BOTTOM_2,
	[0x33] = CTX_BUTTON.BOTTOM_3,
	[0x34] = CTX_BUTTON.BOTTOM_4,
}

local VALUE_INDEX_TO_KEY = {}
local TEXT_INDEX_TO_KEY = {}
local MAX_FOCUS_CHANNEL = 64

local MIXER_PAGE_ORDER = { "fader", "sends", "eq", "dynamics", "input" }
local MIXER_PAGE_LABELS = {
	fader = "Level",
	sends = "Send FX",
	eq = "EQ",
	dynamics = "Dynamics",
	input = "Input",
}

-- Device page selector items used to mirror the active device page back into
-- Remote so Reason can keep its page selection state aligned with the codec UI.
local DEVICE_PAGE_SELECTOR_BANKS = {
    [1] = {
        slots = {
            [1] = "select_device_page_1",
            [2] = "select_device_page_2",
            [3] = "select_device_page_3",
            [4] = "select_device_page_4",
            [5] = "select_device_page_5",
            [6] = "select_device_page_6",
            [7] = "select_device_page_7",
        },
        inactive = "select_device_page_inactive",
    },

    [2] = {
        slots = {
            [1] = "select_device_page2_1",
            [2] = "select_device_page2_2",
            [3] = "select_device_page2_3",
            [4] = "select_device_page2_4",
            [5] = "select_device_page2_5",
            [6] = "select_device_page2_6",
            [7] = "select_device_page2_7",
        },
        inactive = "select_device_page2_inactive",
    },

    [3] = {
        slots = {
            [1] = "select_device_page3_1",
            [2] = "select_device_page3_2",
            [3] = "select_device_page3_3",
            [4] = "select_device_page3_4",
            [5] = "select_device_page3_5",
            [6] = "select_device_page3_6",
            [7] = "select_device_page3_7",
        },
        inactive = "select_device_page3_inactive",
    },
}

-- Human-readable page labels for each registered device.
local DEVICE_PAGE_LABELS = {
    default = { "Page 1" },

	-- DEVICE_PAGE_LABELS_BEGIN
Serum = {
		[1] = "Osc A",
		[2] = "Osc B",
		[3] = "NoiseSub",
		[4] = "Filter",
		[5] = "Env 1",
		[6] = "Env 2/3",
		[7] = "LFO 1",
		[8] = "LFO 2",
		[9] = "FX Dist",
		[10] = "FX Time",
		[11] = "FX Space",
		[12] = "Macros",
	},

Alligator = {
		[1] = "Pattern",
		[2] = "HiPass",
		[3] = "BandPass",
		[4] = "LowPass",
		[5] = "Env/LFO",
		[6] = "TimeFX",
		[7] = "Mix",
	},

["Amp"] = {
		[1] = "Amp",
		[2] = "Tone",
	},

["Bass Amp"] = {
		[1] = "Amp",
		[2] = "Tone",
	},

["BV512"] = {
		[1] = "Main",
		[2] = "Band 1-8",
		[3] = "Band 9-16",
		[4] = "Band 17-24",
		[5] = "Band 25-32",
	},

["CF-101"] = {
		[1] = "Main",
	},

["Channel Dynamics"] = {
		[1] = "Comp",
		[2] = "Gate",
		[3] = "Mix",
	},

["Channel EQ"] = {
		[1] = "Filters",
		[2] = "Low",
		[3] = "Mid",
		[4] = "High",
	},

["COMP-01"] = {
		[1] = "Main",
	},

["D-11"] = {
		[1] = "Main",
	},

["DDL-1"] = {
		[1] = "Main",
	},

["ECF-42"] = {
		[1] = "Main",
	},

["Master Bus Compressor"] = {
		[1] = "Main",
	},

["MClass Compressor"] = {
		[1] = "Main",
	},

["MClass Equalizer"] = {
		[1] = "Low",
		[2] = "Para 1",
		[3] = "Para 2",
		[4] = "High",
	},

["MClass Maximizer"] = {
		[1] = "Main",
	},

["MClass Stereo Imager"] = {
		[1] = "Main",
	},

Neptune = {
		[1] = "Pitch",
		[2] = "Transpose",
		[3] = "Output",
	},

["PEQ-2"] = {
		[1] = "Main",
	},

["PH-90"] = {
		[1] = "Main",
	},

Pulveriser = {
		[1] = "Comp",
		[2] = "Filter",
		[3] = "Tremor",
		[4] = "Mix",
	},

["Quartet"] = {
		[1] = "Global",
		[2] = "Chorus",
		[3] = "BBD",
		[4] = "FFT",
		[5] = "Grain",
	},

["Retro Transformer"] = {
		[1] = "Main",
		[2] = "Mix",
	},

Ripley = {
		[1] = "Delay",
		[2] = "Filter",
		[3] = "Space",
		[4] = "Noise",
		[5] = "Distort",
		[6] = "Digital",
		[7] = "LFO 1",
		[8] = "Mix",
	},

["RV7000"] = {
		[1] = "Main",
		[2] = "Soft 1-4",
		[3] = "Soft 5-8",
	},

["RV-7"] = {
		[1] = "Main",
	},

["Scream 4"] = {
		[1] = "Damage",
		[2] = "Cut",
		[3] = "Body",
		[4] = "Level",
	},

["Sidechain Tool"] = {
		[1] = "Curve",
		[2] = "Trigger",
		[3] = "Detect",
		[4] = "Output",
	},

["Stereo Tool"] = {
		[1] = "Main",
	},

["Sweeper"] = {
		[1] = "Filter",
		[2] = "Env",
		[3] = "LFO",
		[4] = "Follow",
		[5] = "Mix",
	},

Synchronous = {
		[1] = "Dist",
		[2] = "Filter",
		[3] = "Delay",
		[4] = "Reverb",
		[5] = "Mix",
	},

["The Echo"] = {
		[1] = "Delay",
		[2] = "Diffuse",
		[3] = "Filter",
		[4] = "Mix",
	},

["UN-16"] = {
		[1] = "Main",
	},

["Algoritm"] = {
		[1] = "Op1",
		[2] = "Op2",
		[3] = "Op3",
		[4] = "Op4",
		[5] = "Op5",
		[6] = "Op6",
		[7] = "Op7",
		[8] = "Op8",
		[9] = "Op9",
	},

Combinator = {
		[1] = "Macros 1",
		[2] = "Macros 2",
		[3] = "Macros 3",
		[4] = "Macros 4",
	},

["Complex-1"] = {
		[1] = "ComplexOsc",
		[2] = "AnalogOsc",
		[3] = "Filter",
		[4] = "LPG",
		[5] = "Env/LFO",
		[6] = "Shaper",
		[7] = "Comb",
		[8] = "Mix/Amp",
		[9] = "Noise",
		[10] = "Clock/Seq",
		[11] = "Function",
		[12] = "Global/FX",
	},

["Dr.OctoRex"] = {
		[1] = "Loop",
		[2] = "Filter",
		[3] = "AmpEnv",
		[4] = "Mod",
	},

["Electric Bass"] = {
		[1] = "Play",
		[2] = "Tone",
		[3] = "Comp",
		[4] = "Drive",
		[5] = "Chorus",
		[6] = "Reamp",
	},

Europa = {
		[1] = "Osc1 A",
		[2] = "Osc1 B",
		[3] = "Osc2 A",
		[4] = "Osc2 B",
		[5] = "Osc3 A",
		[6] = "Osc3 B",
		[7] = "Mixer",
		[8] = "Filter",
		[9] = "AmpEnv",
		[10] = "EnvRate",
		[11] = "LFO 1",
		[12] = "LFO 2",
		[13] = "LFO 3",
		[14] = "Mod 1-4",
		[15] = "Mod 5-8",
		[16] = "Dist",
		[17] = "ModFX",
		[18] = "Delay",
		[19] = "EQ/Comp",
		[20] = "Reverb",
		[21] = "Global",
	},

["Friktion"] = {
		[1] = "Bow",
		[2] = "Pluck",
	},

Grain = {
		[1] = "Sample",
		[2] = "Grain",
		[3] = "Spectral",
		[4] = "Tape",
		[5] = "Osc",
		[6] = "Mixer",
		[7] = "Filter",
		[8] = "AmpEnv",
		[9] = "EnvRate",
		[10] = "LFO 1",
		[11] = "LFO 2",
		[12] = "LFO 3",
		[13] = "Mod 1-4",
		[14] = "Mod 5-8",
		[15] = "Dist",
		[16] = "ModFX",
		[17] = "Delay",
		[18] = "EQ/Comp",
		[19] = "Reverb",
		[20] = "Global",
		[21] = "Motion",
	},

Humana = {
		[1] = "Sample",
		[2] = "Filter",
		[3] = "Amp",
		[4] = "FX",
		[5] = "Wheel",
	},

ID8 = {
		[1] = "Browse",
		[2] = "Sounds",
		[3] = "Params",
	},

Klang = {
		[1] = "Sample",
		[2] = "Filter",
		[3] = "Amp",
		[4] = "FX",
	},

Kong = {
		[1] = "Level",
		[2] = "Pan",
		[3] = "Tone",
		[4] = "BusSend",
		[5] = "Aux 1",
		[6] = "Aux 2",
		[7] = "Output",
		[8] = "Pitch",
		[9] = "Decay",
		[10] = "DM Lvl",
		[11] = "DM Pit",
		[12] = "DM Dec",
		[13] = "DM Var",
		[14] = "FX1 P1",
		[15] = "FX1 P2",
		[16] = "FX2 P1",
		[17] = "FX2 P2",
		[18] = "DM On",
		[19] = "FX1 On",
		[20] = "FX2 On",
		[21] = "Global",
	},

["Layers"] = {
		[1] = "LayerA",
		[2] = "LayerB",
		[3] = "LayerC",
		[4] = "LayerD",
	},

["Layers Wave"] = {
		[1] = "LayerA",
		[2] = "LayerB",
		[3] = "LayerC",
		[4] = "LayerD",
	},

Malstrom = {
		[1] = "Osc A",
		[2] = "Osc B",
		[3] = "Filter",
		[4] = "Mods",
		[5] = "Wheel",
		[6] = "Global",
	},

Mimic = {
		[1] = "Global",
		[2] = "Engine",
		[3] = "Zone 1",
		[4] = "Zone 2",
		[5] = "Zone 3",
		[6] = "Zone 4",
		[7] = "FX/Send",
		[8] = "Mod",
	},

Monotone = {
		[1] = "Osc",
		[2] = "Filter",
		[3] = "AmpEnv",
		[4] = "LFO/FX",
		[5] = "Global",
	},

["NN19"] = {
		[1] = "Osc",
		[2] = "Filter",
		[3] = "AmpEnv",
		[4] = "Mod",
		[5] = "Wheel",
	},

["NN-XT"] = {
		[1] = "Filter",
		[2] = "Amp/Mod",
	},

["Objekt"] = {
		[1] = "Main",
	},

["Osmium"] = {
		[1] = "Main",
	},

Pangea = {
		[1] = "Sample",
		[2] = "Filter",
		[3] = "Amp",
		[4] = "FX",
		[5] = "Wheel",
	},

["Parsec 2"] = {
		[1] = "EngineA",
		[2] = "EngineB",
	},

["Polytone"] = {
		[1] = "Osc A",
		[2] = "Filter A",
		[3] = "Env A",
		[4] = "Osc B",
		[5] = "Filter B",
		[6] = "Env B",
		[7] = "Global",
		[8] = "FX",
		[9] = "Wheel",
	},

["Processed Pianos"] = {
		[1] = "Acoustic",
		[2] = "Bass",
		[3] = "Cinematic",
	},

["Radical Keys"] = {
		[1] = "Main",
		[2] = "FX",
	},

["Radical Piano"] = {
		[1] = "Tone",
		[2] = "Space",
		[3] = "Keys",
		[4] = "Global",
	},

["Reason Drum Kits"] = {
		[1] = "Kick",
		[2] = "Snare",
		[3] = "Toms",
		[4] = "HiHat",
		[5] = "Ride",
		[6] = "Crash1",
		[7] = "Crash2",
		[8] = "Tamb",
		[9] = "Cross",
		[10] = "Other",
		[11] = "All",
	},

Redrum = {
		[1] = "Level",
		[2] = "Pan",
		[3] = "Send 1",
		[4] = "Send 2",
		[5] = "Pitch",
		[6] = "Length",
		[7] = "VelLvl",
		[8] = "Special",
		[9] = "Pattern",
		[10] = "Select",
	},

Rytmik = {
		[1] = "Level",
		[2] = "Pitch",
		[3] = "Pan",
		[4] = "Delay",
		[5] = "Reverb",
		[6] = "Filter",
		[7] = "Distort",
		[8] = "Master",
	},

["Scenic Hybrid"] = {
		[1] = "EngineA",
		[2] = "EngineB",
		[3] = "FilterA",
		[4] = "FilterB",
		[5] = "ReverbA",
		[6] = "ReverbB",
	},

SubTractor = {
		[1] = "Osc 1",
		[2] = "Osc 2",
		[3] = "Filter",
		[4] = "AmpEnv",
		[5] = "ModEnv",
		[6] = "LFOs",
		[7] = "ModWhl",
		[8] = "Vel/Ext",
	},

Thor = {
		[1] = "Osc 1",
		[2] = "Osc 2",
		[3] = "Osc 3",
		[4] = "Filt 1",
		[5] = "Filt 2",
		[6] = "Filt 3",
		[7] = "Env/LFO",
		[8] = "FX/Seq",
	},

["Umpf Club Drums"] = {
		[1] = "Filter",
		[2] = "Vol/Pan",
		[3] = "Hold/Rel",
	},

["Umpf Retro Beats"] = {
		[1] = "Filter",
		[2] = "Vol/Pan",
		[3] = "Hold/Rel",
	},

["Beat Map"] = {
		[1] = "Map",
		[2] = "Triggers",
		[3] = "Notes",
		[4] = "Mirror",
	},

["Dual Arpeggio"] = {
		[1] = "Arp 1",
		[2] = "Arp 2",
		[3] = "Global",
	},

Matrix = {
		[1] = "Main",
		[2] = "Select",
	},

["Note Echo"] = {
		[1] = "Main",
		[2] = "Step 1-8",
		[3] = "Step 9-17",
	},

["Note Tool"] = {
		[1] = "Pitch",
		[2] = "Velocity",
		[3] = "Length",
		[4] = "Hold",
		[5] = "Route",
	},

["Random Tool"] = {
		[1] = "Chance",
		[2] = "Pitch",
		[3] = "Velocity",
		[4] = "Length",
		[5] = "Global",
	},

["RPG-8"] = {
		[1] = "Main",
		[2] = "Octave",
		[3] = "Pattern",
		[4] = "Steps",
	},

["Scales & Chords"] = {
		[1] = "Scale",
		[2] = "Chord",
	},

["External MIDI"] = {
		[1] = "Main",
		[2] = "Assign",
		[3] = "CV",
	},

["Gain Tool"] = {
		[1] = "Gain",
		[2] = "X-Fade",
		[3] = "Pan",
		[4] = "Route",
	},

["Line Mixer 6:2"] = {
		[1] = "Levels",
		[2] = "Pans",
		[3] = "Aux",
	},

["Mixer 14:2"] = {
		[1] = "Ch 1-8",
		[2] = "Ch 9-14",
		[3] = "EQ 1-8",
		[4] = "EQ 9-14",
		[5] = "Aux 1",
		[6] = "Aux 2",
		[7] = "Aux 3",
		[8] = "Aux 4",
	},

Pulsar = {
		[1] = "LFO 1",
		[2] = "LFO 2",
		[3] = "Env",
		[4] = "Sync",
	},

["Spider Audio"] = {
    	[1] = "Main",
	},

["Spider CV"] = {
    	[1] = "Main",
	},
-- DEVICE_PAGE_LABELS_END
}

local get_focused_channel_name

local function get_selected_device_icon()
	local icon_token = STATE.state["device_icon"] or ""
	return ICON[icon_token] or ICON.CIRCLE_WAVEFORM
end

-- Screen rendering policy by active context mode.
local SCREEN_CONTEXT_SPECS = {
	transport = {
		line1 = function()
			return "Transport"
		end,
		line2 = function()
			return ""
		end,
		icon = function()
			return ICON.PLAYLIST
		end,
	},
	master = {
		line1 = function()
			return STATE.selected_track_name ~= "" and STATE.selected_track_name or "Master Section"
		end,
		line2 = function()
			return get_focused_channel_name()
		end,
		icon = function()
			return ICON.FADERS
		end,
	},
	mixer = {
		line1 = function()
			return STATE.selected_track_name ~= "" and STATE.selected_track_name or "Mixer"
		end,
		line2 = function()
			return "Mix Channel"
		end,
		icon = function()
			return ICON.CROSSFADE
		end,
	},
	device = {
		line1 = function()
			return STATE.selected_track_name ~= "" and STATE.selected_track_name or "Device"
		end,
		line2 = function()
        	return STATE.selected_device ~= "" and STATE.selected_device or "Device"
		end,
		icon = function()
			return get_selected_device_icon()
		end,
	},
}

local function get_mixer_page_label(page)
	return MIXER_PAGE_LABELS[page] or page
end

local function get_device_page_labels(device_name)
	return DEVICE_PAGE_LABELS[device_name] or DEVICE_PAGE_LABELS.default
end

local function get_device_page_order(device_name)
	local pages = get_device_page_labels(device_name)
	local order = {}

	for i = 1, #pages do
		order[i] = i
	end

	return order
end

local function get_device_page_label(device_name, page)
	local pages = get_device_page_labels(device_name)
	return pages[page] or ("Page " .. tostring(page))
end

local function get_context_screen_spec(context_mode)
	return SCREEN_CONTEXT_SPECS[context_mode] or SCREEN_CONTEXT_SPECS.device
end
-- ===== END 19_ConfigAndConstants.lua =====

-- ===== BEGIN 20_ItemsAndInputs.lua =====
local ITEMS = {
	-- Transport / global
	{ name = "rew", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "ffwd", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "stop", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "play", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "record", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "loop", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "tap", input = "button", output = "value", min = 0, max = 1 },
	{ name = "metro", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "save", input = "button" },
	{ name = "quantize", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "undo", input = "button" },
	{ name = "redo", input = "button" },
	{ name = "position", input = "delta" },

	-- Banking / targeting
	{ name = "main_encoder_push", input = "button" },
	{ name = "prev_bank_8", input = "button" },
	{ name = "next_bank_8", input = "button" },
	{ name = "target_track_delta", input = "delta" },
	{ name = "target_prev_track", input = "button" },
	{ name = "target_next_track", input = "button" },
	{ name = "selected_track_name", output = "text", track_state = true },
	{ name = "target_prev_patch", input = "button" },
	{ name = "target_next_patch", input = "button" },
	{ name = "any_track_solo", output = "value", min = 0, max = 1, track_state = true },
	{ name = "target_mode", output = "text", track_state = true },
	{ name = "device_name", output = "text", track_state = true },	
	{ name = "device_icon", output = "text", track_state = true },
	-- Device page selectors - bank 1
	{ name = "select_device_page_1", input = "button" },
	{ name = "select_device_page_2", input = "button" },
	{ name = "select_device_page_3", input = "button" },
	{ name = "select_device_page_4", input = "button" },
	{ name = "select_device_page_5", input = "button" },
	{ name = "select_device_page_6", input = "button" },
	{ name = "select_device_page_7", input = "button" },
	{ name = "select_device_page_inactive", input = "button" },

	-- Device page selectors - bank 2
	{ name = "select_device_page2_1", input = "button" },
	{ name = "select_device_page2_2", input = "button" },
	{ name = "select_device_page2_3", input = "button" },
	{ name = "select_device_page2_4", input = "button" },
	{ name = "select_device_page2_5", input = "button" },
	{ name = "select_device_page2_6", input = "button" },
	{ name = "select_device_page2_7", input = "button" },
	{ name = "select_device_page2_inactive", input = "button" },

	-- Device page selectors - bank 3
	{ name = "select_device_page3_1", input = "button" },
	{ name = "select_device_page3_2", input = "button" },
	{ name = "select_device_page3_3", input = "button" },
	{ name = "select_device_page3_4", input = "button" },
	{ name = "select_device_page3_5", input = "button" },
	{ name = "select_device_page3_6", input = "button" },
	{ name = "select_device_page3_7", input = "button" },
	{ name = "select_device_page3_inactive", input = "button" },

	-- Faders / touch
    { name = "fader_1", input = "value", output = "value", min = 0, max = 127, track_state = true },
    { name = "fader_2", input = "value", output = "value", min = 0, max = 127, track_state = true },
    { name = "fader_3", input = "value", output = "value", min = 0, max = 127, track_state = true },
    { name = "fader_4", input = "value", output = "value", min = 0, max = 127, track_state = true },
    { name = "fader_5", input = "value", output = "value", min = 0, max = 127, track_state = true },
    { name = "fader_6", input = "value", output = "value", min = 0, max = 127, track_state = true },
    { name = "fader_7", input = "value", output = "value", min = 0, max = 127, track_state = true },
    { name = "fader_8", input = "value", output = "value", min = 0, max = 127, track_state = true },
    { name = "fader_9", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "fader_touch_1", input = "button", min = 0, max = 1 },
	{ name = "fader_touch_2", input = "button", min = 0, max = 1 },
	{ name = "fader_touch_3", input = "button", min = 0, max = 1 },
	{ name = "fader_touch_4", input = "button", min = 0, max = 1 },
	{ name = "fader_touch_5", input = "button", min = 0, max = 1 },
	{ name = "fader_touch_6", input = "button", min = 0, max = 1 },
	{ name = "fader_touch_7", input = "button", min = 0, max = 1 },
	{ name = "fader_touch_8", input = "button", min = 0, max = 1 },
	{ name = "fader_touch_9", input = "button", min = 0, max = 1 },
	{ name = "encoder_1", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "encoder_2", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "encoder_3", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "encoder_4", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "encoder_5", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "encoder_6", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "encoder_7", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "encoder_8", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "encoder_9", input = "delta", output = "value", min = 1, max = 999, track_state = true },
	{ name = "encoder_touch_1", input = "button" },
	{ name = "encoder_touch_2", input = "button" },
	{ name = "encoder_touch_3", input = "button" },
	{ name = "encoder_touch_4", input = "button" },
	{ name = "encoder_touch_5", input = "button" },
	{ name = "encoder_touch_6", input = "button" },
	{ name = "encoder_touch_7", input = "button" },
	{ name = "encoder_touch_8", input = "button" },
	{ name = "encoder_touch_9", input = "button" },

	-- Screen / context buttons
	{ name = "screen_button_1", input = "button" },
	{ name = "screen_button_2", input = "button" },
	{ name = "screen_button_3", input = "button" },
	{ name = "screen_button_4", input = "button" },
	{ name = "screen_button_5", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "screen_button_6", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "screen_button_7", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "screen_button_8", input = "button" },

	-- Mixer channel state
	{ name = "channel_name_1", output = "text", track_state = true },
	{ name = "channel_name_2", output = "text", track_state = true },
	{ name = "channel_name_3", output = "text", track_state = true },
	{ name = "channel_name_4", output = "text", track_state = true },
	{ name = "channel_name_5", output = "text", track_state = true },
	{ name = "channel_name_6", output = "text", track_state = true },
	{ name = "channel_name_7", output = "text", track_state = true },
	{ name = "channel_name_8", output = "text", track_state = true },
	{ name = "focused_channel", input = "value", output = "value", min = 1, max = 64, track_state = true },
	{ name = "select_target_mixer", input = "button" },
	{ name = "select_target_device", input = "button" },

	-- Mixer pages
	{ name = "select_mixer_page_fader", input = "button" },
	{ name = "select_mixer_page_sends", input = "button" },
	{ name = "select_mixer_page_eq", input = "button" },
	{ name = "select_mixer_page_dynamics", input = "button" },
	{ name = "select_mixer_page_input", input = "button" },
	{ name = "prev_mixer_variation", input = "button" },
	{ name = "next_mixer_variation", input = "button" },	

	{ name = "mixer_mute_1", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_mute_2", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_mute_3", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_mute_4", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_mute_5", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_mute_6", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_mute_7", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_mute_8", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_solo_1", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_solo_2", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_solo_3", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_solo_4", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_solo_5", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_solo_6", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_solo_7", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "mixer_solo_8", input = "button", output = "value", min = 0, max = 1, track_state = true },	
	{ name = "send_level_1", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "send_level_2", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "send_level_3", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "send_level_4", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "send_level_5", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "send_level_6", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "send_level_7", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "send_level_8", input = "value", output = "value", min = 0, max = 127, track_state = true },
	{ name = "send_on_1", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "send_on_2", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "send_on_3", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "send_on_4", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "send_on_5", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "send_on_6", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "send_on_7", input = "button", output = "value", min = 0, max = 1, track_state = true },
	{ name = "send_on_8", input = "button", output = "value", min = 0, max = 1, track_state = true },	
	{ name = "mix_level", input = "value", output = "value", min = 0, max = 1000, track_state = true },
	{ name = "mix_pan", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "mix_width", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "eq_lpf_freq", input = "delta", output = "value", min = 0, max = 1000, track_state = true },
	{ name = "eq_hpf_freq", input = "delta", output = "value", min = 0, max = 1000, track_state = true },
	{ name = "eq_hf_gain", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "eq_hf_freq", input = "delta", output = "value", min = 0, max = 1000, track_state = true },
	{ name = "eq_hmf_gain", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "eq_hmf_freq", input = "delta", output = "value", min = 0, max = 1000, track_state = true },
	{ name = "eq_hmf_q", input = "delta", output = "value", min = 0, max = 100, track_state = true },
	{ name = "eq_lmf_gain", input = "delta", output = "value", min = -100, max = 100, track_state = true },
	{ name = "eq_lmf_freq", input = "value", output = "value", min = 0, max = 1000, track_state = true },
	{ name = "eq_lmf_q", input = "value", output = "value", min = 0, max = 100, track_state = true },
	{ name = "dyn_c_ratio", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "dyn_c_threshold", input = "delta", output = "value", min = -127, max = 0, track_state = true },
	{ name = "dyn_c_release", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "dyn_g_range", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "dyn_g_threshold", input = "delta", output = "value", min = -127, max = 0, track_state = true },
	{ name = "dyn_g_release", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "dyn_g_hold", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "input_gain", input = "delta", output = "value", min = -64, max = 63, track_state = true },

	-- Device virtual controls
	{ name = "device_encoder_1", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "device_encoder_2", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "device_encoder_3", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "device_encoder_4", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "device_encoder_5", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "device_encoder_6", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "device_encoder_7", input = "delta", output = "value", min = 0, max = 127, track_state = true },
	{ name = "device_encoder_8", input = "delta", output = "value", min = 0, max = 127, track_state = true },	
}

local INPUTS = {
	{ pattern = "b0 14 ?<???x>", name = "stop" },
	{ pattern = "b0 15 ?<???x>", name = "play" },
	{ pattern = "b0 16 ?<???x>", name = "record" },
	{ pattern = "b0 17 ?<???x>", name = "tap" },
	{ pattern = "b0 18 ?<???x>", name = "loop" },
	{ pattern = "b0 19 ?<???x>", name = "rew" },
	{ pattern = "b0 1a ?<???x>", name = "ffwd" },
	{ pattern = "b0 1b ?<???x>", name = "metro" },
	{ pattern = "b0 29 ?<???x>", name = "save" },
	{ pattern = "b0 2a ?<???x>", name = "quantize" },
	{ pattern = "b0 2b ?<???x>", name = "undo" },
	{ pattern = "b0 2c ?<???x>", name = "redo" },
	{ pattern = "b0 74 xx", name = "position", value = "x-64" },
	{ pattern = "b0 75 ?<???x>", name = "main_encoder_push" },
}
-- ===== END 20_ItemsAndInputs.lua =====

-- ===== BEGIN 30_DefaultsAndMappings.lua =====
local function seed_numbered_keys(dst, prefix, first_index, last_index, value)
	for i = first_index, last_index do
		dst[prefix .. tostring(i)] = value
	end
end

local function build_default_state()
	local state = {
		stop = 0,
		play = 0,
		record = 0,
		loop = 0,
		rew = 0,
		ffwd = 0,
		metro = 0,
		quantize = 0,

		screen_button_5 = 0,
		screen_button_6 = 0,
		screen_button_7 = 0,
		any_track_solo = 0,

		selected_track_name = "",
		target_mode = "",
		device_name = "",
		device_icon = "",

		mix_level = 0,
		mix_pan = 0,
		mix_width = 0,

		eq_lpf_freq = 0,
		eq_hpf_freq = 0,
		eq_hf_gain = 0,
		eq_hf_freq = 0,
		eq_hmf_gain = 0,
		eq_hmf_freq = 0,
		eq_hmf_q = 0,
		eq_lmf_gain = 0,
		eq_lmf_freq = 0,
		eq_lmf_q = 0,

		dyn_c_ratio = 0,
		dyn_c_threshold = 0,
		dyn_c_release = 0,
		dyn_g_range = 0,
		dyn_g_threshold = 0,
		dyn_g_release = 0,
		dyn_g_hold = 0,

		input_gain = 0,
		encoder_9 = 120,
	}

	seed_numbered_keys(state, "channel_name_", 1, 8, "")
	seed_numbered_keys(state, "fader_", 1, 9, 0)
	seed_numbered_keys(state, "encoder_", 1, 8, 0)
	seed_numbered_keys(state, "mixer_mute_", 1, 8, 0)
	seed_numbered_keys(state, "mixer_solo_", 1, 8, 0)
	seed_numbered_keys(state, "send_level_", 1, 8, 0)
	seed_numbered_keys(state, "send_on_", 1, 8, 0)
	seed_numbered_keys(state, "device_encoder_", 1, 8, 0)

	return state
end

local function build_default_sent_state()
	local state = {
		stop = -1,
		play = -1,
		record = -1,
		loop = -1,
		rew = -1,
		ffwd = -1,
		metro = -1,
		quantize = -1,

		screen_button_5 = -1,
		screen_button_6 = -1,
		screen_button_7 = -1,
		any_track_solo = -1,

		selected_track_name = "",
		target_mode = "",
		device_name = "",
		device_icon = "",

		mix_level = -1,
		mix_pan = -999,
		mix_width = -999,

		eq_lpf_freq = -999,
		eq_hpf_freq = -999,
		eq_hf_gain = -999,
		eq_hf_freq = -999,
		eq_hmf_gain = -999,
		eq_hmf_freq = -999,
		eq_hmf_q = -999,
		eq_lmf_gain = -999,
		eq_lmf_freq = -1,
		eq_lmf_q = -1,

		dyn_c_ratio = -999,
		dyn_c_threshold = -999,
		dyn_c_release = -999,
		dyn_g_range = -999,
		dyn_g_threshold = -999,
		dyn_g_release = -999,
		dyn_g_hold = -999,

		input_gain = -999,
		encoder_9 = -999,
	}

	seed_numbered_keys(state, "channel_name_", 1, 8, "")
	seed_numbered_keys(state, "fader_", 1, 9, -1)
	seed_numbered_keys(state, "encoder_", 1, 8, -999)
	seed_numbered_keys(state, "mixer_mute_", 1, 8, -1)
	seed_numbered_keys(state, "mixer_solo_", 1, 8, -1)
	seed_numbered_keys(state, "send_level_", 1, 8, -1)
	seed_numbered_keys(state, "send_on_", 1, 8, -1)
	seed_numbered_keys(state, "device_encoder_", 1, 8, -1)

	return state
end

local DEFAULT_STATE = build_default_state()
local DEFAULT_SENT_STATE = build_default_sent_state()

local LED_MAP = {
	stop = { led = LED.STOP, on = COLOR.WHITE, off = COLOR.WHITE_DIM },
	play = { led = LED.PLAY, on = COLOR.GREEN, off = COLOR.GREEN_DIM },
	record = { led = LED.RECORD, on = COLOR.RED, off = COLOR.RED_DIM },
	loop = { led = LED.LOOP, on = COLOR.WHITE, off = COLOR.WHITE_DIM },
	rew = { led = LED.REW, on = COLOR.WHITE, off = COLOR.WHITE_DIM },
	ffwd = { led = LED.FFWD, on = COLOR.WHITE, off = COLOR.WHITE_DIM },
	metro = { led = LED.METRONOME, on = COLOR.WHITE, off = COLOR.WHITE_DIM },
	quantize = { led = LED.QUANTIZE, on = COLOR.WHITE, off = COLOR.WHITE_DIM }
}

local LOCAL_MOMENTARY_LED_CONFIG = {
	tap = { led = LED.TAP, on = COLOR.WHITE, off = COLOR.AMBER_DIM },
	undo = { led = LED.UNDO, on = COLOR.WHITE, off = COLOR.WHITE_DIM },
	redo = { led = LED.REDO, on = COLOR.WHITE, off = COLOR.WHITE_DIM }
}

local LOCAL_MOMENTARY_LED_MAP = {}

local LED_ORDER = {
	"stop",
	"play",
	"record",
	"loop",
	"rew",
	"ffwd",
	"metro",
	"quantize"
}

local LOCAL_MOMENTARY_LED_ORDER = {
	"tap",
	"undo",
	"redo"
}
-- ===== END 30_DefaultsAndMappings.lua =====

-- ===== BEGIN 40_Utils.lua =====
local emit_virtual_control
local sync_selected_channel_from_focus

-- Resets the local momentary LED cache used for buttons whose LED state is
-- maintained by the codec rather than mirrored from host track_state items.
local function init_local_led_state()
	STATE.local_led_state = {}
	STATE.local_led_sent = {}

	for _, key in ipairs(LOCAL_MOMENTARY_LED_ORDER) do
		STATE.local_led_state[key] = 0
		STATE.local_led_sent[key] = -1
	end
end

-- Shallow-copy a flat table. Used for duplicating default runtime state tables
-- into live mutable state during codec initialization.
local function copy_table(src)
	local dst = {}
	for k, v in pairs(src) do
		dst[k] = v
	end
	return dst
end

-- Returns the current Remote clock in milliseconds when available.
local function now_ms()
	if remote.get_time_ms ~= nil then
		return remote.get_time_ms()
	end

	return os.time() * 1000
end

local function string_to_hex_bytes(str)
	local bytes = {}
	for i = 1, #str do
		bytes[#bytes + 1] = string.format("%02x", string.byte(str, i))
	end
	return table.concat(bytes, " ")
end


-- Constrains a numeric value to the supplied inclusive range.
local function clamp(value, min_value, max_value)
	if value < min_value then return min_value end
	if value > max_value then return max_value end
	return value
end

local function pan_to_hw_value(pan)
	pan = clamp(pan or 0, -100, 100)
	return clamp(math.floor(((pan + 100) / 200) * 127 + 0.5), 0, 127)
end

-- Builds fast lookup maps between Remote item indices and codec state keys.
-- Only items flagged with track_state are mirrored back into STATE.state.
local function build_index_maps()
	STATE.idx = {}
	VALUE_INDEX_TO_KEY = {}
	TEXT_INDEX_TO_KEY = {}

	for i, item in ipairs(ITEMS) do
		STATE.idx[item.name] = i

		if item.track_state then
			if item.output == "text" then
				TEXT_INDEX_TO_KEY[i] = item.name
			else
				VALUE_INDEX_TO_KEY[i] = item.name
			end
		end
	end
end

local function extract_cc_from_pattern(pattern)
	local cc_hex = string.match(pattern, "^b0%s+([0-9a-fA-F][0-9a-fA-F])%s")
	if cc_hex ~= nil then
		return tonumber(cc_hex, 16)
	end
	return nil
end

-- Builds a CC-to-LED description table for controls whose LED feedback is
-- handled locally instead of coming from host state changes.
local function build_local_momentary_led_map()
	LOCAL_MOMENTARY_LED_MAP = {}

	for _, input in ipairs(INPUTS) do
		local cfg = LOCAL_MOMENTARY_LED_CONFIG[input.name]
		if cfg ~= nil then
			local cc = extract_cc_from_pattern(input.pattern)
			assert(cc ~= nil, "Could not extract CC from pattern for local LED item: " .. input.name)

			LOCAL_MOMENTARY_LED_MAP[input.name] = {
				cc = cc,
				led = cfg.led,
				on = cfg.on,
				off = cfg.off
			}
		end
	end

	for _, key in ipairs(LOCAL_MOMENTARY_LED_ORDER) do
		assert(
			LOCAL_MOMENTARY_LED_MAP[key] ~= nil,
			"Missing local momentary LED mapping for item: " .. key
		)
	end
end

local function format_level_value(value)
	value = value or 0
	return string.format("Level: %d", value)
end

local function format_pan_value(value)
	value = clamp(math.floor((value or 0) + 0.5), -100, 100)

	if value == 0 then
		return "Center"
	elseif value < 0 then
		return string.format("L: %d", math.abs(value))
	else
		return string.format("R: %d", value)
	end
end

local function mark_screen_dirty()
	STATE.screen_dirty = true
end

local function mark_soft_buttons_dirty()
	STATE.soft_buttons_dirty = true
end

local function get_bank_first_channel()
	return STATE.bank_offset + 1
end

local function get_bank_last_channel()
	return STATE.bank_offset + 8
end

local function set_focused_strip(strip_index)
	if strip_index >= 1 and strip_index <= 8 then
		STATE.focused_strip = strip_index
	end
end

local function focus_strip(strip, event)
	set_focused_strip(strip)
	sync_selected_channel_from_focus()

	if event ~= nil then
		emit_virtual_control("focused_channel", STATE.selected_channel, event)
	end

	mark_screen_dirty()
	mark_soft_buttons_dirty()
end

local function bank_down()
	if STATE.bank_offset >= 8 then
		STATE.bank_offset = STATE.bank_offset - 8
		STATE.bank_hint_until = now_ms() + 1500
		mark_screen_dirty()
	end
end

local function bank_up()
	local next_offset = STATE.bank_offset + 8
	if next_offset > (MAX_FOCUS_CHANNEL - 8) then
		next_offset = MAX_FOCUS_CHANNEL - 8
	end
	if next_offset < 0 then
		next_offset = 0
	end

	if next_offset ~= STATE.bank_offset then
		STATE.bank_offset = next_offset
		STATE.bank_hint_until = now_ms() + 1500
		if STATE.focused_strip > 8 then
			STATE.focused_strip = 8
		end

		sync_selected_channel_from_focus()
		mark_screen_dirty()
		mark_soft_buttons_dirty()
	end
end

local function get_focused_channel_number()
	return STATE.bank_offset + STATE.focused_strip
end

local function get_channel_name_for_strip(strip_index)
	local key = "channel_name_" .. tostring(strip_index)
	local name = STATE.state[key] or ""

	if name ~= "" then
		return name
	end

	return string.format("Channel %d", STATE.bank_offset + strip_index)
end

get_focused_channel_name = function()
	local key = "channel_name_" .. tostring(STATE.focused_strip)
	local name = STATE.state[key] or ""
	if name ~= "" then
		return name
	end
	return string.format("Channel %d", get_focused_channel_number())
end

local function popup_active()
	return STATE.popup_visible
end

-- Shared popup initializer used by all popup presentation modes.
local function show_popup(mode, line1, line2, hw_value, icon, duration_ms)
	STATE.popup_mode = mode
	STATE.popup_line1 = line1 or ""
	STATE.popup_line2 = line2 or ""
	POPUP_ICON = icon or ICON.FADERS
	STATE.popup_hw_value = clamp(hw_value or 0, 0, 127)
	STATE.last_popup_input_ms = now_ms()
	STATE.popup_visible = true
	mark_screen_dirty()
end

local function show_text_popup(line1, line2, icon, duration_ms)
	show_popup("text", line1, line2, 0, icon, duration_ms)
end

local function show_fader_graphic_popup(line1, line2, hw_value, duration_ms)
	show_popup("fader", line1, line2, hw_value, ICON.FADERS, duration_ms)
end

local function show_knob_graphic_popup(line1, line2, hw_value, duration_ms)
	show_popup("knob", line1, line2, hw_value, ICON.FADERS, duration_ms)
end

local function get_channel_name_for_fader(strip_index)
	if strip_index == 9 then
		return "Master Volume"
	end
	return get_channel_name_for_strip(strip_index)
end

local function show_fader_popup(strip_index, raw_value)
	local line1
	local line2

	if STATE.context_mode == "master" then
		line1 = get_channel_name_for_fader(strip_index)
		line2 = format_level_value(raw_value)
	else
		line1 = STATE.selected_track_name ~= "" and STATE.selected_track_name or "Track"
		line2 = format_level_value(raw_value)
	end

	show_fader_graphic_popup(line1, line2, raw_value or 0)
end

local function format_percent_0_100(value)
	value = clamp(value or 0, 0, 127)
	return string.format("%d%%", math.floor((value / 127) * 100 + 0.5))
end

local function get_send_label(strip_index)
	return string.format("Send FX %d", strip_index)
end

local function show_send_popup(strip_index, level_value)
	show_knob_graphic_popup(
		get_send_label(strip_index),
		format_percent_0_100(level_value),
		clamp(level_value or 0, 0, 127)
	)
end

local function show_send_encoder_popup(strip_index)
	local current_value = STATE.state["send_level_" .. tostring(strip_index)] or 0
	show_send_popup(strip_index, current_value)
end

local function show_pan_encoder_popup(strip_index)
	local line1 = get_channel_name_for_strip(strip_index)
	local pan_value = STATE.state["encoder_" .. tostring(strip_index)] or 0
	local line2 = format_pan_value(pan_value)
	local hw_value = pan_to_hw_value(pan_value)

	show_knob_graphic_popup(line1, line2, hw_value)
end


local function format_tempo_value(value)
	value = value or 120
	return string.format("%d BPM", math.floor(value + 0.5))
end

local function show_encoder_popup(strip_index)
	if strip_index == 9 then
		local tempo_value = STATE.state["encoder_9"] or 120
		local hw_value = clamp(math.floor((tempo_value / 999) * 127 + 0.5), 0, 127)

		show_knob_graphic_popup("Tempo", format_tempo_value(tempo_value), hw_value)
		return
	end

	if STATE.context_mode == "mixer" and STATE.mixer_page == "sends" then
		show_send_encoder_popup(strip_index)
		return
	end

	show_pan_encoder_popup(strip_index)
end

local function get_focused_channel_absolute()
	return STATE.bank_offset + STATE.focused_strip
end

sync_selected_channel_from_focus = function()
	STATE.selected_channel = get_focused_channel_absolute()
end

local function ctx_icon_toggle_style(is_on)
	return is_on and CTX_STYLE.ICON_ACTIVE or CTX_STYLE.ICON_BLACK_BG
end

local function emit_item_input(item_name, value, event)
	remote.handle_input({
		item = STATE.idx[item_name],
		value = value,
		time_stamp = event.time_stamp
	})
end

local function emit_button_press(item_name, event, pressed)
	emit_item_input(item_name, pressed and 1 or 0, event)
end

-- Emits a virtual Remote input event for a codec-defined item.
emit_virtual_control = function(item_name, value, event)
	remote.handle_input({
		item = STATE.idx[item_name],
		value = value,
		time_stamp = event.time_stamp
	})
end

local MIXER_PAGE_SELECTOR_ITEM = {
	fader = "select_mixer_page_fader",
	sends = "select_mixer_page_sends",
	eq = "select_mixer_page_eq",
	dynamics = "select_mixer_page_dynamics",
	input = "select_mixer_page_input",
}

local function sync_reason_document_target_group(event)
	if event == nil then
		return
	end

	if STATE.context_mode == "device" then
		emit_button_press("select_target_device", event, true)
	elseif STATE.context_mode == "mixer" or STATE.context_mode == "master" then
		emit_button_press("select_target_mixer", event, true)
	end
end

local function sync_mixer_page_group(event)
	if event == nil or STATE.context_mode ~= "mixer" then
		return
	end

	local item_name = MIXER_PAGE_SELECTOR_ITEM[STATE.mixer_page]
	if item_name ~= nil then
		emit_button_press(item_name, event, true)
	end
end

local DEVICE_PAGES_PER_BANK = 7
local DEVICE_PAGE_BANK_COUNT = 3

local function get_device_page_bank_slot(page)
    local zero_based = (page or 1) - 1
    local bank = math.floor(zero_based / DEVICE_PAGES_PER_BANK) + 1
    local slot = (zero_based % DEVICE_PAGES_PER_BANK) + 1
    return bank, slot
end

local function get_device_page_bank_capacity()
    return DEVICE_PAGES_PER_BANK * DEVICE_PAGE_BANK_COUNT
end

local function sync_device_page_group(event)
    if event == nil or STATE.context_mode ~= "device" then
        return
    end

    local bank, slot = get_device_page_bank_slot(STATE.device_page)

    for bank_index = 1, DEVICE_PAGE_BANK_COUNT do
        local bank_cfg = DEVICE_PAGE_SELECTOR_BANKS[bank_index]
        if bank_cfg ~= nil then
            if bank_index == bank then
                local item_name = bank_cfg.slots[slot]
                if item_name ~= nil then
                    emit_button_press(item_name, event, true)
                end
            else
                emit_button_press(bank_cfg.inactive, event, true)
            end
        end
    end
end

-- Synchronizes the codec UI context from the host-reported target_mode string.
-- Unknown modes intentionally fall back to device context.
local function sync_context_from_target_mode(event)
	local old_context = STATE.context_mode
	local old_mixer_page = STATE.mixer_page

	local mode = string.lower((STATE.target_mode or ""):gsub("^%s+", ""):gsub("%s+$", ""))

	if mode == "transport" then
		STATE.context_mode = "transport"
	elseif mode == "master" then
		STATE.context_mode = "master"
		STATE.mixer_page = "fader"
	elseif mode == "mixer" then
		STATE.context_mode = "mixer"
	else
		STATE.context_mode = "device"
	end

	if STATE.context_mode ~= old_context or STATE.mixer_page ~= old_mixer_page then
		mark_screen_dirty()
		mark_soft_buttons_dirty()
	end

	sync_reason_document_target_group(event)

	if STATE.context_mode == "mixer" then
		sync_mixer_page_group(event)
	elseif STATE.context_mode == "device" then
		sync_device_page_group(event)
	end
end

local function get_ordered_value(order, current, step)
	local idx = 1

	for i, value in ipairs(order) do
		if value == current then
			idx = i
			break
		end
	end

	idx = idx + step
	if idx < 1 then
		idx = #order
	elseif idx > #order then
		idx = 1
	end

	return order[idx]
end

local function set_mixer_page(page, event)
	STATE.mixer_page = page
	mark_screen_dirty()
	mark_soft_buttons_dirty()
	sync_mixer_page_group(event)
end

local function prev_mixer_page(event)
	set_mixer_page(get_ordered_value(MIXER_PAGE_ORDER, STATE.mixer_page or MIXER_PAGE_ORDER[1], -1), event)
end

local function next_mixer_page(event)
	set_mixer_page(get_ordered_value(MIXER_PAGE_ORDER, STATE.mixer_page or MIXER_PAGE_ORDER[1], 1), event)
end

local function set_device_page(page, event)
	STATE.device_page = page
	mark_screen_dirty()
	mark_soft_buttons_dirty()
	sync_device_page_group(event)
end

local function prev_device_page(event)
	local order = get_device_page_order(STATE.selected_device)
	set_device_page(get_ordered_value(order, STATE.device_page or order[1], -1), event)
end

local function next_device_page(event)
	local order = get_device_page_order(STATE.selected_device)
	set_device_page(get_ordered_value(order, STATE.device_page or order[1], 1), event)
end

local function get_device_page_indicator()
    local order = get_device_page_order(STATE.selected_device)
    local total = #order

    if total <= 1 then
        return ""
    end

    local current = STATE.device_page or 1
    if current < 1 then current = 1 end
    if current > total then current = total end

    return tostring(current) .. "/" .. tostring(total)
end

-- Resolves which virtual Remote item a physical fader should drive for the
-- current context and page.
local function get_fader_input_route(strip_index)
	if strip_index < 1 or strip_index > 9 then
		return nil
	end

	if strip_index == 9 then
		if STATE.context_mode == "master" then
			return "route_master_level"
		elseif STATE.context_mode == "device" then
			return "fader_9"
		else
			return nil
		end
	end

	if STATE.context_mode == "master" then
		return "route_master_level"
	elseif STATE.context_mode == "mixer" then
		if STATE.mixer_page == "fader" and strip_index == 1 then
			return "mix_level"
		elseif STATE.mixer_page == "eq" and strip_index == 1 then
			return "eq_lmf_freq"
		elseif STATE.mixer_page == "eq" and strip_index == 2 then
			return "eq_lmf_q"
		end
	elseif STATE.context_mode == "device" then
		return "fader_" .. tostring(strip_index)
	end

	return nil
end

-- Resolves which virtual Remote item a physical encoder should drive for the
-- current context and page.
local function get_encoder_input_route(strip_index)
	if strip_index == 9 then
		return "tempo"
	end

	if STATE.context_mode == "master" then
		return "route_master_pan"
	elseif STATE.context_mode == "mixer" then
		if STATE.mixer_page == "sends" then
			return "send_level_" .. tostring(strip_index)
		elseif STATE.mixer_page == "fader" then
			if strip_index == 1 then return "mix_pan" end
			if strip_index == 2 then return "mix_width" end
		elseif STATE.mixer_page == "eq" then
			local map = {
				[1]="eq_lpf_freq",[2]="eq_hpf_freq",[3]="eq_hf_gain",[4]="eq_hf_freq",
				[5]="eq_hmf_gain",[6]="eq_hmf_freq",[7]="eq_hmf_q",[8]="eq_lmf_gain"
			}
			return map[strip_index]
		elseif STATE.mixer_page == "dynamics" then
			local map = {
				[1]="dyn_c_ratio",[2]="dyn_c_threshold",[3]="dyn_c_release",[4]="dyn_g_range",
				[5]="dyn_g_threshold",[6]="dyn_g_release",[7]="dyn_g_hold"
			}
			return map[strip_index]
		elseif STATE.mixer_page == "input" then
			if strip_index == 1 then return "input_gain" end
		end
	elseif STATE.context_mode == "device" then
		if strip_index <= 8 then
			return "device_encoder_" .. tostring(strip_index)
		end
	end

	return nil
end

local function get_item_feedback_text(item_name)
	local idx = STATE.idx[item_name]
	if idx == nil then
		return nil, nil
	end

	local st = remote.get_item_state(idx)

	local line1 = nil
	local line2 = nil

	if st ~= nil then
		if st.remote_item_name ~= nil and st.remote_item_name ~= "" then
			line1 = st.remote_item_name
		end

		if st.text_value ~= nil and st.text_value ~= "" then
			line2 = st.text_value
		end

		if (line1 == nil or line1 == "") and st.name_and_value ~= nil and st.name_and_value ~= "" then
			local colon_pos = string.find(st.name_and_value, ":")
			if colon_pos ~= nil then
				line1 = string.sub(st.name_and_value, 1, colon_pos - 1)
				line2 = string.sub(st.name_and_value, colon_pos + 2)
			end
		end
	end

	if line1 == nil or line1 == "" then
		local n = remote.get_item_name(idx)
		if n ~= nil and n ~= "" then
			line1 = n
		end
	end

	if (line1 == nil or line1 == "") or (line2 == nil or line2 == "") then
		local nv = remote.get_item_name_and_value(idx)
		if nv ~= nil and nv ~= "" then
			local colon_pos = string.find(nv, ":")
			if colon_pos ~= nil then
				if line1 == nil or line1 == "" then
					line1 = string.sub(nv, 1, colon_pos - 1)
				end
				if line2 == nil or line2 == "" then
					line2 = string.sub(nv, colon_pos + 2)
				end
			elseif line2 == nil or line2 == "" then
				line2 = nv
			end
		end
	end

	return line1, line2
end

local function show_tempo_popup_from_value(tempo_value)
	local hw_value = clamp(math.floor((tempo_value / 999) * 127 + 0.5), 0, 127)
	show_knob_graphic_popup("Tempo", format_tempo_value(tempo_value), hw_value)
end

local function show_pan_popup(strip_index, pan_value)
	show_knob_graphic_popup(
		get_channel_name_for_strip(strip_index),
		format_pan_value(pan_value),
		pan_to_hw_value(pan_value)
	)
end

local function show_encoder_delta_popup(strip_index, delta)
	local route = get_encoder_input_route(strip_index)

	if route == "tempo" then
		local current_value = STATE.state["encoder_9"] or 120
		local predicted_value = clamp(current_value + delta, 1, 999)
		show_tempo_popup_from_value(predicted_value)
		return predicted_value

	elseif route == "route_master_pan" then
		local current_value = STATE.state["encoder_" .. tostring(strip_index)] or 0
		local predicted_value = clamp(current_value + delta, -100, 100)
		show_pan_popup(strip_index, predicted_value)
		return predicted_value

	elseif string.match(route or "", "^send_level_%d+$") then
		local current_value = STATE.state[route] or 0
		local predicted_value = clamp(current_value + delta, 0, 127)
		show_send_popup(strip_index, predicted_value)
		return predicted_value

	elseif route == "mix_pan" then
		local current_value = STATE.state["mix_pan"] or 0
		local predicted_value = clamp(current_value + delta, -100, 100)
		show_knob_graphic_popup("Pan", format_pan_value(predicted_value), pan_to_hw_value(predicted_value))
		return predicted_value

	elseif route == "mix_width" then
		local current_value = STATE.state["mix_width"] or 0
		local predicted_value = clamp(current_value + delta, 0, 127)
		show_knob_graphic_popup("Stereo Width", format_percent_0_100(predicted_value), predicted_value)
		return predicted_value
	end	
	return nil
end

local function get_device_page_bank_info(page)
    local zero_based = page - 1
    local bank = math.floor(zero_based / 7) + 1
    local slot = (zero_based % 7) + 1
    return bank, slot
end

local function show_device_mapped_popup(item_name, hw_value, is_fader)
	local line1, line2 = get_item_feedback_text(item_name)

	if line1 == nil or line1 == "" then
		return
		-- line1 = item_name
	end
	if line2 == nil or line2 == "" then
		line2 = ""
	end

	local v = clamp(hw_value or 0, 0, 127)

	if is_fader then
		show_fader_graphic_popup(line1, line2, v)
	else
		show_knob_graphic_popup(line1, line2, v)
	end
end

local function is_encoder_touch_cc(cc)
	return (cc >= 0x08 and cc <= 0x10) or cc == 0x26
end

local function is_fader_touch_cc(cc)
	return (cc >= 0x1C and cc <= 0x1F) or (cc >= 0x21 and cc <= 0x25)
end

local function handle_soft_button(button_id, event, pressed)
	if STATE.context_mode == "transport" then
		return
	end

	if STATE.context_mode == "master" then
		if button_id == CTX_BUTTON.TOP_3 then
			if pressed then
				bank_down()
				emit_button_press("prev_bank_8", event, true)
			end
		elseif button_id == CTX_BUTTON.TOP_4 then
			if pressed then
				bank_up()
				emit_button_press("next_bank_8", event, true)
			end
		elseif button_id == CTX_BUTTON.BOTTOM_1 then
			emit_button_press("mixer_mute_" .. tostring(STATE.focused_strip), event, pressed)
		elseif button_id == CTX_BUTTON.BOTTOM_2 then
			emit_button_press("mixer_solo_" .. tostring(STATE.focused_strip), event, pressed)
		end
		return
	end

	if STATE.context_mode == "device" then
		if button_id == CTX_BUTTON.TOP_3 then
			if pressed then
				prev_device_page(event)
			end
		elseif button_id == CTX_BUTTON.TOP_4 then
			if pressed then
				next_device_page(event)
			end
		elseif button_id == CTX_BUTTON.BOTTOM_1 then
			if pressed then
				emit_button_press("select_target_device", event, true)
				STATE.deferred_soft_action = "screen_button_5"
				STATE.deferred_soft_context = "device"
			end
		elseif button_id == CTX_BUTTON.BOTTOM_2 then
			if pressed then
				emit_button_press("select_target_device", event, true)
				STATE.deferred_soft_action = "screen_button_6"
				STATE.deferred_soft_context = "device"
			end
		elseif button_id == CTX_BUTTON.BOTTOM_3 then
			if pressed then
				emit_button_press("target_prev_patch", event, true)
			end
		elseif button_id == CTX_BUTTON.BOTTOM_4 then
			if pressed then
				emit_button_press("target_next_patch", event, true)
			end
		end
		return
	end

	if STATE.context_mode == "mixer" then
		if button_id == CTX_BUTTON.TOP_3 then
			if pressed then
				prev_mixer_page(event)
			end
		elseif button_id == CTX_BUTTON.TOP_4 then
			if pressed then
				next_mixer_page(event)
			end
		elseif button_id == CTX_BUTTON.BOTTOM_1 then
			emit_button_press("screen_button_5", event, pressed)
		elseif button_id == CTX_BUTTON.BOTTOM_2 then
			emit_button_press("screen_button_6", event, pressed)
		end
	end
end
-- ===== END 40_Utils.lua =====

-- ===== BEGIN 50_MidiBuilders.lua =====
local function make_screen_event(page, line1, line2, icon, colortype1, color1, colortype2, color2)
	line1 = line1 or ""
	line2 = line2 or ""
	colortype1 = colortype1 or 1
	colortype2 = colortype2 or 1
	color1 = color1 or COLOR.WHITE
	color2 = color2 or COLOR.WHITE

	local a1 = string_to_hex_bytes(line1)
	local a2 = string_to_hex_bytes(line2)

	local msg =
		"f0 00 20 6b 7f 42 " ..
		"00 02 04 " ..
		string.format("%02x ", page) ..
		"00 " .. a1 .. " 00 " ..
		"01 " .. string.format("%02x", colortype1) .. " 00 " ..
		"02 " .. string.format("%02x %02x %02x", color1[1], color1[2], color1[3]) .. " 00 " ..
		"03 " .. a2 .. " 00 " ..
		"04 " .. string.format("%02x", colortype2) .. " 00 " ..
		"05 " .. string.format("%02x %02x %02x", color2[1], color2[2], color2[3]) .. " 00 "

	if icon ~= nil then
		msg = msg .. "06 " .. string.format("%02x", icon) .. " 00 "
	end

	return remote.make_midi(msg .. "f7")
end

local function make_screen_icon_event(line1, line2, icon, colortype1, color1, colortype2, color2)
	return make_screen_event(0x10, line1, line2, icon, colortype1, color1, colortype2, color2)
end

local function make_led_event(led_id, r, g, b)
	return remote.make_midi(string.format(
		"f0 00 20 6b 7f 42 00 02 03 %02x %02x %02x %02x 00 f7",
		led_id, r, g, b
	))
end

local function make_popup_icon_event(line1, colortype1, color1, line2, colortype2, color2, icon)
	return make_screen_event(0x1b, line1, line2, icon, colortype1, color1, colortype2, color2)
end

local function make_fader_popup_event(line1, line2, hw_value, colortype, color)
	line1 = line1 or ""
	line2 = line2 or ""
	colortype = colortype or 1
	color = color or COLOR.WHITE
	hw_value = hw_value or 0

	local a1 = string_to_hex_bytes(line2)
	local a2 = string_to_hex_bytes(line1)

	local msg =
		"f0 00 20 6b 7f 42 " ..
		"00 02 04 " ..
		"1d " ..
		"00 " .. a1 .. " 00 " ..
		"01 " .. a2 .. " 00 " ..
		"02 " .. string.format("%02x", hw_value) .. " 00 " ..
		"03 " .. string.format("%02x", colortype) .. " 00 " ..
		"04 " .. string.format("%02x %02x %02x", color[1], color[2], color[3]) .. " 00 " ..
		"f7"

	return remote.make_midi(msg)
end

local function make_knob_popup_event(line1, line2, hw_value, colortype, color)
	line1 = line1 or ""
	line2 = line2 or ""
	colortype = colortype or 1
	color = color or COLOR.WHITE
	hw_value = hw_value or 0

	local a1 = string_to_hex_bytes(line2)
	local a2 = string_to_hex_bytes(line1)

	local msg =
		"f0 00 20 6b 7f 42 " ..
		"00 02 04 " ..
		"1c " ..
		"00 " .. a1 .. " 00 " ..
		"01 " .. a2 .. " 00 " ..
		"02 " .. string.format("%02x", hw_value) .. " 00 " ..
		"03 " .. string.format("%02x", colortype) .. " 00 " ..
		"04 " .. string.format("%02x %02x %02x", color[1], color[2], color[3]) .. " 00 " ..
		"f7"

	return remote.make_midi(msg)
end

local function make_ctx_button_event(button_id, button_type, line_number, color_type, icon, color, line1, line2)
	local msg =
		"f0 00 20 6b 7f 42 00 02 04 " ..
		string.format("%02x ", button_id)

	if button_type ~= nil then
		msg = msg .. string.format("00 %02x 00 ", button_type)
	end

	if line_number ~= nil then
		msg = msg .. string.format("01 %02x 00 ", line_number)
	end

	if color_type ~= nil then
		msg = msg .. string.format("02 %02x 00 ", color_type)
	end

	if icon ~= nil then
		msg = msg .. string.format("03 %02x 00 ", icon)
	end

	if color ~= nil then
		msg = msg .. string.format("04 %02x %02x %02x 00 ", color[1], color[2], color[3])
	end

	if line1 ~= nil then
		msg = msg .. "05 " .. string_to_hex_bytes(line1) .. " 00 "
	end

	if line2 ~= nil then
		msg = msg .. "06 " .. string_to_hex_bytes(line2) .. " 00 "
	end

	msg = msg .. "f7"
	return remote.make_midi(msg)
end

local function make_ctx_button_clear_event(button_id)
	return remote.make_midi(string.format(
		"f0 00 20 6b 7f 42 00 02 04 %02x 00 00 00 f7",
		button_id
	))
end
-- ===== END 50_MidiBuilders.lua =====

-- ===== BEGIN 60_OutputLogic.lua =====
local function append_led_updates(ret)
	for _, key in ipairs(LED_ORDER) do
		if STATE.state[key] ~= STATE.sent[key] then
			local cfg = LED_MAP[key]
			local color = (STATE.state[key] > 0) and cfg.on or cfg.off
			ret[#ret + 1] = make_led_event(cfg.led, color[1], color[2], color[3])
			STATE.sent[key] = STATE.state[key]
		end
	end
end

local function append_local_momentary_led_updates(ret)
	for _, key in ipairs(LOCAL_MOMENTARY_LED_ORDER) do
		local cfg = LOCAL_MOMENTARY_LED_MAP[key]
		if STATE.local_led_state[key] ~= STATE.local_led_sent[key] then
			local color = (STATE.local_led_state[key] > 0) and cfg.on or cfg.off
			ret[#ret + 1] = make_led_event(cfg.led, color[1], color[2], color[3])
			STATE.local_led_sent[key] = STATE.local_led_state[key]
		end
	end
end

local function append_blank_ctx_button(ret, button_id)
	ret[#ret + 1] = make_ctx_button_event(
		button_id,
		nil,
		0x01,
		0x01,
		nil,
		nil,
		"",
		""
	)
end

local function append_text_ctx_button(ret, button_id, label, style, color)
	ret[#ret + 1] = make_ctx_button_event(
		button_id,
		style or CTX_STYLE.TEXT_BLACK_BG,
		0x01,
		0x01,
		nil,
		color or COLOR.WHITE,
		label,
		nil
	)
end

local function append_icon_ctx_button(ret, button_id, icon, is_on, on_color, off_color)
	ret[#ret + 1] = make_ctx_button_event(
		button_id,
		ctx_icon_toggle_style(is_on),
		0x01,
		0x01,
		icon,
		is_on and on_color or off_color,
		nil,
		nil
	)
end

local function get_any_track_solo()
	return (STATE.state["any_track_solo"] or 0) > 0
end

local function get_master_focus_toggle_state()
	local actual_mute_on = (STATE.state["mixer_mute_" .. tostring(STATE.focused_strip)] or 0) > 0
	local actual_solo_on = (STATE.state["mixer_solo_" .. tostring(STATE.focused_strip)] or 0) > 0
	return actual_mute_on or (get_any_track_solo() and not actual_solo_on), actual_solo_on
end

local function get_proxy_toggle_state()
	local actual_mute_on = (STATE.state["screen_button_5"] or 0) > 0
	local actual_solo_on = (STATE.state["screen_button_6"] or 0) > 0
	return actual_mute_on or (get_any_track_solo() and not actual_solo_on), actual_solo_on
end

local function render_main_screen()
	local spec = get_context_screen_spec(STATE.context_mode)
	return make_screen_icon_event(
		spec.line1(),
		spec.line2(),
		spec.icon(),
		1, COLOR.WHITE,
		1, COLOR.WHITE
	)
end

local function append_all_blank_ctx_buttons(ret)
	append_blank_ctx_button(ret, CTX_BUTTON.TOP_1)
	append_blank_ctx_button(ret, CTX_BUTTON.TOP_2)
	append_blank_ctx_button(ret, CTX_BUTTON.TOP_3)
	append_blank_ctx_button(ret, CTX_BUTTON.TOP_4)
	append_blank_ctx_button(ret, CTX_BUTTON.BOTTOM_1)
	append_blank_ctx_button(ret, CTX_BUTTON.BOTTOM_2)
	append_blank_ctx_button(ret, CTX_BUTTON.BOTTOM_3)
	append_blank_ctx_button(ret, CTX_BUTTON.BOTTOM_4)
end

local function append_master_soft_buttons(ret)
	local mute_on, solo_on = get_master_focus_toggle_state()

	append_text_ctx_button(ret, CTX_BUTTON.TOP_1, string.format("Ch %d - %d", get_bank_first_channel(), get_bank_last_channel()), CTX_STYLE.TEXT_TINT_BG, COLOR.WHITE)
	append_blank_ctx_button(ret, CTX_BUTTON.TOP_2)
	append_text_ctx_button(ret, CTX_BUTTON.TOP_3, "Bank -")
	append_text_ctx_button(ret, CTX_BUTTON.TOP_4, "Bank +")
	append_icon_ctx_button(ret, CTX_BUTTON.BOTTOM_1, SMALL_ICON.MUTE, mute_on, COLOR.RED, COLOR.RED_DIM)
	append_icon_ctx_button(ret, CTX_BUTTON.BOTTOM_2, SMALL_ICON.SOLO, solo_on, COLOR.GREEN, COLOR.GREEN_DIM)
	append_blank_ctx_button(ret, CTX_BUTTON.BOTTOM_3)
	append_blank_ctx_button(ret, CTX_BUTTON.BOTTOM_4)
end

local function append_proxy_bottom_toggle_buttons(ret)
	local mute_on, solo_on = get_proxy_toggle_state()
	append_icon_ctx_button(ret, CTX_BUTTON.BOTTOM_1, SMALL_ICON.MUTE, mute_on, COLOR.RED, COLOR.RED_DIM)
	append_icon_ctx_button(ret, CTX_BUTTON.BOTTOM_2, SMALL_ICON.SOLO, solo_on, COLOR.GREEN, COLOR.GREEN_DIM)
end

local function append_mixer_soft_buttons(ret)
	append_text_ctx_button(ret, CTX_BUTTON.TOP_1, get_mixer_page_label(STATE.mixer_page), CTX_STYLE.TEXT_TINT_BG, COLOR.WHITE)
	append_blank_ctx_button(ret, CTX_BUTTON.TOP_2)
	append_text_ctx_button(ret, CTX_BUTTON.TOP_3, "Page -")
	append_text_ctx_button(ret, CTX_BUTTON.TOP_4, "Page +")
	append_proxy_bottom_toggle_buttons(ret)
	append_blank_ctx_button(ret, CTX_BUTTON.BOTTOM_3)
	append_blank_ctx_button(ret, CTX_BUTTON.BOTTOM_4)
end

local function append_device_soft_buttons(ret)
	local page_label = get_device_page_label(STATE.selected_device, STATE.device_page)
	local page_indicator = get_device_page_indicator()

	append_text_ctx_button(ret, CTX_BUTTON.TOP_1, page_label, CTX_STYLE.TEXT_TINT_BG, COLOR.WHITE)

	if page_indicator ~= "" then
		append_text_ctx_button(ret, CTX_BUTTON.TOP_2, page_indicator, CTX_STYLE.TEXT_TINT_BG, COLOR.BLACK)
	else
		append_blank_ctx_button(ret, CTX_BUTTON.TOP_2)
	end

	append_text_ctx_button(ret, CTX_BUTTON.TOP_3, "Page -")
	append_text_ctx_button(ret, CTX_BUTTON.TOP_4, "Page +")
	append_proxy_bottom_toggle_buttons(ret)
	append_text_ctx_button(ret, CTX_BUTTON.BOTTOM_3, "Patch -")
	append_text_ctx_button(ret, CTX_BUTTON.BOTTOM_4, "Patch +")
end

local SOFT_BUTTON_RENDERERS = {
	transport = append_all_blank_ctx_buttons,
	master = append_master_soft_buttons,
	mixer = append_mixer_soft_buttons,
	device = append_device_soft_buttons,
}

local function append_active_page_soft_buttons(ret)
	ret[#ret + 1] = make_ctx_button_clear_event(CTX_BUTTON.CLEAR_ALL)
	local render = SOFT_BUTTON_RENDERERS[STATE.context_mode] or SOFT_BUTTON_RENDERERS.device
	render(ret)
end

local function render_popup_screen()
	if STATE.popup_mode == "fader" then
		return make_fader_popup_event(
			STATE.popup_line1,
			STATE.popup_line2,
			STATE.popup_hw_value,
			1,
			COLOR.WHITE
		)
	elseif STATE.popup_mode == "knob" then
		return make_knob_popup_event(
			STATE.popup_line1,
			STATE.popup_line2,
			STATE.popup_hw_value,
			1,
			COLOR.WHITE
		)
	end

	return make_popup_icon_event(
		STATE.popup_line1,
		1, COLOR.WHITE,
		STATE.popup_line2,
		1, COLOR.WHITE,
		POPUP_ICON
	)
end
-- ===== END 60_OutputLogic.lua =====

-- ===== BEGIN 70_RemoteCallbacks.lua =====
--[ REMOTE FUNCTIONS ]--

-- Registers all Remote items and auto-input patterns, then builds lookup maps
-- used by the rest of the codec during runtime.
function remote_init(manufacturer, model)
	remote.define_items(ITEMS)
	remote.define_auto_inputs(INPUTS)
	build_index_maps()
	build_local_momentary_led_map()
end

-- Probes MIDI ports to find a KeyLab mk3 DAW port pair by sending a standard
-- identity request and matching Arturia's identity reply.
function remote_probe(manufacturer, model, prober)
	assert(manufacturer == "Arturia")
	assert(model == "KeyLab 88 mk3 DAW" or model == "KeyLab 61 mk3 DAW")

	local request_events = {
		remote.make_midi("f0 7e 7f 06 01 f7")
	}

	local response_mask = "f0 7e ?? 06 02 00 20 6b 02 00 0a 08 7f 7f 7f 7f f7"

	local function match_events(mask, events)
		for _, event in ipairs(events) do
			if remote.match_midi(mask, event) ~= nil then
				return true
			end
		end
		return false
	end

	local results = {}
	local used_in_ports = {}

	for out_port_index = 1, prober.out_ports do
		prober.midi_send_function(out_port_index, request_events)
		prober.wait_function(50)

		for in_port_index = 1, prober.in_ports do
			local events = prober.midi_receive_function(in_port_index)

			if match_events(response_mask, events) and not used_in_ports[in_port_index] then
				results[#results + 1] = {
					in_ports = { in_port_index },
					out_ports = { out_port_index }
				}
				used_in_ports[in_port_index] = true
			end
		end
	end

	return results
end

-- Resets all runtime-only codec state at the beginning of a session.
local function reset_runtime_state()
	STATE.state = copy_table(DEFAULT_STATE)
	STATE.sent = copy_table(DEFAULT_SENT_STATE)
	init_local_led_state()

	STATE.bank_offset = 0
	STATE.focused_strip = 1
	STATE.screen_dirty = true
	STATE.soft_buttons_dirty = true

	STATE.popup_visible = false
	STATE.popup_expires_at = 0
	STATE.popup_line1 = ""
	STATE.popup_line2 = ""
	STATE.popup_mode = "text"
	STATE.popup_hw_value = 0
	POPUP_ICON = ICON.FADERS

	STATE.selected_channel = 1
	STATE.selected_track_name = ""
	STATE.context_mode = "transport"
	STATE.selected_device = ""
	STATE.target_mode = ""
	STATE.mixer_page = "fader"
	STATE.device_page = 1
	STATE.bank_hint_until = 0
	STATE.deferred_soft_action = nil
	STATE.deferred_soft_context = nil
	STATE.last_popup_input_ms = 0	
end

-- Called by Reason when the codec becomes active for a surface instance.
function remote_prepare_for_use()
	reset_runtime_state()

	return {
		remote.make_midi("f0 00 20 6b 7f 42 00 02 05 01 f7"),
		make_screen_icon_event(
			BOOT_LINE_1,
			BOOT_LINE_2,
			BOOT_ICON,
			1, COLOR.WHITE,
			1, COLOR.GREEN
		)
	}
end

function remote_release_from_use()
	return {
		remote.make_midi("f0 00 20 6b 7f 42 00 02 05 00 f7"),
		make_screen_icon_event(
			BOOT_LINE_1,
			DISCONNECT_LINE,
			BOOT_ICON,
			1, COLOR.WHITE,
			1, COLOR.RED
		)
	}
end

-- Called when Reason auto-feeds the current mapped item value back to the codec.
-- Used here only for popup feedback, not for primary state synchronization.
function remote_on_auto_input(item_index)
	if item_index >= STATE.idx["fader_1"] and item_index <= STATE.idx["fader_8"] then
		local strip = item_index - STATE.idx["fader_1"] + 1
		if STATE.context_mode == "device" then
			show_device_mapped_popup("fader_" .. tostring(strip), STATE.state["fader_" .. tostring(strip)] or 0, true)
		else
			show_fader_popup(strip, STATE.state["fader_" .. tostring(strip)] or 0)
		end
		return
	end

	if item_index == STATE.idx["fader_9"] then
		show_fader_popup(9, STATE.state["fader_9"] or 0)
		return
	end

	if item_index >= STATE.idx["device_encoder_1"] and item_index <= STATE.idx["device_encoder_8"] then
		local strip = item_index - STATE.idx["device_encoder_1"] + 1
		if STATE.context_mode == "device" then
			show_device_mapped_popup("device_encoder_" .. tostring(strip), STATE.state["device_encoder_" .. tostring(strip)] or 0, false)
		else
			show_encoder_popup(strip)
		end
		return
	end

	if item_index == STATE.idx["encoder_9"] then
		show_encoder_popup(9)
		return
	end
end

local function apply_selected_device_name(device_name)
	STATE.selected_device = device_name or ""

	local order = get_device_page_order(STATE.selected_device)
	set_device_page(order[1] or 1, nil)
end

-- Mirrors host state changes into the codec's local cache and updates derived UI
-- state such as focus, context, and current device page.
function remote_set_state(changed_items)
	local should_refresh_screen = false
	local target_mode_changed = false

	local popup_should_be_visible = (now_ms() - (STATE.last_popup_input_ms or 0)) < POPUP_DURATION_MS
	if popup_should_be_visible ~= STATE.popup_visible then
		STATE.popup_visible = popup_should_be_visible
		should_refresh_screen = true
	end

	for _, item_index in ipairs(changed_items) do
		local value_key = VALUE_INDEX_TO_KEY[item_index]
		if value_key ~= nil then
			local value = remote.get_item_value(item_index)
			STATE.state[value_key] = value

			if value_key == "screen_button_5"
					or value_key == "screen_button_6"
					or value_key == "screen_button_7"
					or value_key == "any_track_solo"
					or string.match(value_key, "^mixer_mute_%d$")
					or string.match(value_key, "^mixer_solo_%d$") then
				mark_soft_buttons_dirty()
			end

			if string.match(value_key, "^encoder_%d$")
				or string.match(value_key, "^send_level_%d$")
				or value_key == "mix_level"
				or value_key == "mix_pan"
				or value_key == "mix_width"
				or string.match(value_key, "^eq_")
				or string.match(value_key, "^dyn_")
				or value_key == "input_gain" then
				should_refresh_screen = true

			elseif value_key == "focused_channel" then
				local focused_channel = math.floor(value or 1)
				if focused_channel < 1 then
					focused_channel = 1
				end
				if focused_channel > MAX_FOCUS_CHANNEL then
					focused_channel = MAX_FOCUS_CHANNEL
				end

				local zero_based = focused_channel - 1
				STATE.bank_offset = math.floor(zero_based / 8) * 8
				STATE.focused_strip = (zero_based % 8) + 1
				STATE.selected_channel = focused_channel
				should_refresh_screen = true
				mark_soft_buttons_dirty()
			end
		else
			local text_key = TEXT_INDEX_TO_KEY[item_index]
			if text_key ~= nil then
				STATE.state[text_key] = remote.get_item_text_value(item_index)
				should_refresh_screen = true
			end

			if text_key == "selected_track_name" then
				STATE.selected_track_name = STATE.state[text_key] or ""

			elseif text_key == "device_name" then
				apply_selected_device_name(STATE.state[text_key])

			elseif text_key == "target_mode" then
				STATE.target_mode = STATE.state[text_key] or ""
				target_mode_changed = true
				mark_soft_buttons_dirty()
			end
		end
	end

	STATE.target_mode = STATE.state["target_mode"] or STATE.target_mode or ""
	if target_mode_changed then
		sync_context_from_target_mode(nil)
	end

	if should_refresh_screen then
		mark_screen_dirty()
	end
end

-- Called by Reason whenever the codec may emit outbound MIDI to the surface.
-- This is the single flush point for LEDs, soft buttons, and LCD rendering.
function remote_deliver_midi(max_bytes, port)
	local ret = {}

	append_led_updates(ret)
	append_local_momentary_led_updates(ret)

	if STATE.soft_buttons_dirty then
		append_active_page_soft_buttons(ret)
		STATE.soft_buttons_dirty = false
	end

	if STATE.bank_hint_until ~= 0 and now_ms() >= STATE.bank_hint_until then
		STATE.bank_hint_until = 0
		mark_screen_dirty()
	end

	if STATE.screen_dirty then
		if popup_active() then
			ret[#ret + 1] = render_popup_screen()
		else
			ret[#ret + 1] = render_main_screen()
		end
		STATE.screen_dirty = false
	end

	return ret
end

local function handle_soft_button_midi(event)
	local soft = remote.match_midi("b0 xx ?<???y>", event)
	if soft == nil then
		return false
	end

	local button_id = SOFT_BUTTON_CC_TO_ID[soft.x]
	if button_id == nil then
		return false
	end

	handle_soft_button(button_id, event, soft.y > 0)
	return true
end

local function handle_local_momentary_led_midi(event)
	for _, key in ipairs(LOCAL_MOMENTARY_LED_ORDER) do
		local cfg = LOCAL_MOMENTARY_LED_MAP[key]
		local match = remote.match_midi(string.format("b0 %02x ?<???x>", cfg.cc), event)
		if match ~= nil then
			STATE.local_led_state[key] = (match.x > 0) and 1 or 0
			return true
		end
	end

	return false
end

local function handle_touch_midi(event)
	local touch = remote.match_midi("b0 xx ?<???y>", event)
	if touch == nil or touch.y <= 0 then
		return false
	end

	local strip = TOUCH_CC_TO_STRIP[touch.x]
	if strip == nil then
		return false
	end

	focus_strip(strip, event)
	sync_reason_document_target_group(event)

	if STATE.context_mode == "device" then
		if is_encoder_touch_cc(touch.x) and strip <= 8 then
			show_device_mapped_popup("device_encoder_" .. tostring(strip), STATE.state["device_encoder_" .. tostring(strip)] or 0, false)
			return true
		elseif is_fader_touch_cc(touch.x) then
			show_device_mapped_popup("fader_" .. tostring(strip), STATE.state["fader_" .. tostring(strip)] or 0, true)
			return true
		end
	end

	if is_encoder_touch_cc(touch.x) then
		if strip == 9 then
			show_encoder_popup(9)
		else
			show_encoder_popup(strip)
		end
		return true
	elseif is_fader_touch_cc(touch.x) then
		if strip == 9 then
			show_fader_popup(9, STATE.state["fader_9"] or 0)
		else
			show_fader_popup(strip, STATE.state["fader_" .. tostring(strip)] or 0)
		end
		return true
	end

	return true
end

local function handle_main_encoder_turn_midi(event)
	local main_turn = remote.match_midi("b0 74 xx", event)
	if main_turn == nil then
		return false
	end

	sync_reason_document_target_group(event)

	local delta = main_turn.x - 64
	if delta > 0 then
		emit_button_press("target_next_track", event, true)
	elseif delta < 0 then
		emit_button_press("target_prev_track", event, true)
	end

	return true
end

local function handle_main_encoder_push_midi(event)
	local main_push = remote.match_midi("b0 75 ?<???x>", event)
	if main_push == nil then
		return false
	end

	return true
end

local FADER_INPUT_HANDLERS = {
	route_master_level = function(strip, cc_value, event)
		emit_virtual_control("fader_" .. tostring(strip), cc_value, event)
	end,

	mix_level = function(strip, cc_value, event)
		local scaled = math.floor((cc_value / 127) * 1000 + 0.5)
		emit_virtual_control("mix_level", scaled, event)
	end,

	eq_lmf_freq = function(strip, cc_value, event)
		local scaled = math.floor((cc_value / 127) * 1000 + 0.5)
		emit_virtual_control("eq_lmf_freq", scaled, event)
	end,

	eq_lmf_q = function(strip, cc_value, event)
		local scaled = math.floor((cc_value / 127) * 100 + 0.5)
		emit_virtual_control("eq_lmf_q", scaled, event)
	end,
}

local ENCODER_INPUT_HANDLERS = {
	tempo = function(strip, delta, event)
		emit_virtual_control("encoder_9", delta, event)
	end,

	route_master_pan = function(strip, delta, event)
		emit_virtual_control("encoder_" .. tostring(strip), delta, event)
	end,

	mix_pan = function(strip, delta, event)
		emit_virtual_control("mix_pan", delta, event)
	end,

	mix_width = function(strip, delta, event)
		emit_virtual_control("mix_width", delta, event)
	end,

	input_gain = function(strip, delta, event)
		emit_virtual_control("input_gain", delta, event)
	end,
}

-- Routes a physical fader movement to the currently active virtual control and
-- updates popup feedback immediately using the raw hardware value.
local function handle_fader_input(strip, cc_value, event)
	local route = get_fader_input_route(strip)
	if route == nil then
		return
	end

	if STATE.context_mode == "device" and string.match(route, "^fader_%d+$") then
		show_device_mapped_popup(route, cc_value, true)
		emit_virtual_control(route, cc_value, event)
		return
	end

	show_fader_popup(strip, cc_value)

	local handler = FADER_INPUT_HANDLERS[route]
	if handler ~= nil then
		handler(strip, cc_value, event)
	end
end

-- Routes a physical encoder turn to the currently active virtual control and
-- handles both absolute-style predicted popups and delta-based host input.
local function handle_encoder_input(strip, delta, event)
	local route = get_encoder_input_route(strip)
	if route == nil then
		return
	end

	if string.match(route, "^send_level_%d+$") then
		show_encoder_delta_popup(strip, delta)
		local current_value = STATE.state[route] or 0
		local new_value = clamp(current_value + delta, 0, 127)
		emit_virtual_control(route, new_value, event)
		return
	end

	if STATE.context_mode == "device" and string.match(route, "^device_encoder_%d+$") then
		local current_value = STATE.state[route] or 0
		local predicted = clamp(current_value + delta, 0, 127)
		show_device_mapped_popup(route, predicted, false)
		emit_virtual_control(route, delta, event)
		return
	end

	show_encoder_delta_popup(strip, delta)

	local handler = ENCODER_INPUT_HANDLERS[route]
	if handler ~= nil then
		handler(strip, delta, event)
	end
end

local function handle_cc_value_midi(event)
	local cc_value = remote.match_midi("b0 xx yy", event)
	if cc_value == nil then
		return false
	end

	local fader_strip = FADER_CC_TO_STRIP[cc_value.x]
	if fader_strip ~= nil then
		handle_fader_input(fader_strip, cc_value.y, event)
		return true
	end

	local encoder_strip = ENCODER_CC_TO_STRIP[cc_value.x]
	if encoder_strip ~= nil then
		handle_encoder_input(encoder_strip, cc_value.y - 64, event)
		return true
	end

	return false
end

-- Main MIDI entry point. Returns true only for events that should continue
-- through Remote's default processing path.
function remote_process_midi(event)
	if STATE.deferred_soft_action ~= nil then
		emit_button_press(STATE.deferred_soft_action, event, true)
		emit_button_press(STATE.deferred_soft_action, event, false)
		STATE.deferred_soft_action = nil
		STATE.deferred_soft_context = nil
		return false
	end	
	if handle_soft_button_midi(event) then
		return false
	end

	if handle_local_momentary_led_midi(event) then
		return false
	end

	if handle_touch_midi(event) then
		return false
	end

	if handle_main_encoder_turn_midi(event) then
		return true
	end

	if handle_main_encoder_push_midi(event) then
		return true
	end

	if handle_cc_value_midi(event) then
		return false
	end

	return false
end
-- ===== END 70_RemoteCallbacks.lua =====
