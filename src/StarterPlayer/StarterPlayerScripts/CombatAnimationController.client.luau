local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local ItemDatabase = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ItemDatabase"))
local CombatConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("CombatConfig"))
local player = Players.LocalPlayer

local IDENTITY = CFrame.identity
local STANCE_RESPONSE = 9
local LOCOMOTION_RESPONSE = 11
local RUN_BLEND_START_SPEED = 9
local FULL_RUN_SPEED = 15
local RIFTWING_RELIC_ID = "riftwing_crest"
local RIFTWING_RESPONSE = 4.4
local RIFTWING_GLIDE_RESPONSE = 6
local RIFTWING_HEIGHT = 0.7
local RIFTWING_BOB_HEIGHT = 0.1
-- Official Roblox Levitation bundle tracks. Only the animation IDs are used;
-- no third-party scripts or models are imported into the experience.
local RIFTWING_IDLE_ANIMATION_ID = "rbxassetid://616006778"
local RIFTWING_MOVE_ANIMATION_ID = "rbxassetid://616010382"
local RIFTWING_TRACK_FADE = 0.32
local RIFTWING_TRACK_EPSILON = 0.001
local BOW_IK_RESPONSE = 16
local VOID_AWAKENING_ITEM_ID = "void_needle"
local VOID_RECOIL_TIME = 0.58
local VOID_RELEASE_START = 1.62
local VOID_RELEASE_TIME = 1.18
local ATTACK_HANDOFF_EPSILON = 0.001

-- Infinite Worlds combat is authored against the full R15 hierarchy. Roblox's
-- avatar type itself is selected in Studio's Avatar Settings, so this contract
-- keeps the controller from binding an R6 shoulder as if it had elbows/wrists.
local R15_REQUIRED_PARTS = {
	"HumanoidRootPart",
	"LowerTorso",
	"UpperTorso",
	"Head",
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"RightUpperLeg",
	"RightLowerLeg",
	"RightFoot",
	"LeftUpperLeg",
	"LeftLowerLeg",
	"LeftFoot",
}

local R15_JOINT_SPECS = {
	{ key = "root", names = { "Root", "RootJoint" }, drivenPart = "LowerTorso" },
	{ key = "waist", names = { "Waist" }, drivenPart = "UpperTorso" },
	{ key = "neck", names = { "Neck" }, drivenPart = "Head" },
	{ key = "rightShoulder", names = { "RightShoulder" }, drivenPart = "RightUpperArm" },
	{ key = "rightElbow", names = { "RightElbow" }, drivenPart = "RightLowerArm" },
	{ key = "rightWrist", names = { "RightWrist" }, drivenPart = "RightHand" },
	{ key = "leftShoulder", names = { "LeftShoulder" }, drivenPart = "LeftUpperArm" },
	{ key = "leftElbow", names = { "LeftElbow" }, drivenPart = "LeftLowerArm" },
	{ key = "leftWrist", names = { "LeftWrist" }, drivenPart = "LeftHand" },
	{ key = "rightHip", names = { "RightHip" }, drivenPart = "RightUpperLeg" },
	{ key = "rightKnee", names = { "RightKnee" }, drivenPart = "RightLowerLeg" },
	{ key = "leftHip", names = { "LeftHip" }, drivenPart = "LeftUpperLeg" },
	{ key = "leftKnee", names = { "LeftKnee" }, drivenPart = "LeftLowerLeg" },
}

local RiftwingAttackPose = {
	[1] = {
		windup = {
			root = CFrame.new(-0.06, 0.03, 0.07) * CFrame.Angles(math.rad(4), math.rad(-18), math.rad(-6)),
			rightHip = CFrame.Angles(math.rad(-8), 0, math.rad(5)),
			leftHip = CFrame.Angles(math.rad(10), 0, math.rad(-4)),
			rightKnee = CFrame.Angles(math.rad(15), 0, 0),
			leftKnee = CFrame.Angles(math.rad(-4), 0, 0),
		},
		strike = {
			root = CFrame.new(0.09, -0.02, -0.25) * CFrame.Angles(math.rad(-8), math.rad(27), math.rad(8)),
			rightHip = CFrame.Angles(math.rad(12), 0, math.rad(3)),
			leftHip = CFrame.Angles(math.rad(-5), 0, math.rad(-3)),
			rightKnee = CFrame.Angles(math.rad(-5), 0, 0),
			leftKnee = CFrame.Angles(math.rad(12), 0, 0),
		},
	},
	[2] = {
		windup = {
			root = CFrame.new(0.07, 0.04, 0.08) * CFrame.Angles(math.rad(3), math.rad(22), math.rad(7)),
			rightHip = CFrame.Angles(math.rad(9), 0, math.rad(4)),
			leftHip = CFrame.Angles(math.rad(-7), 0, math.rad(-5)),
			rightKnee = CFrame.Angles(math.rad(-3), 0, 0),
			leftKnee = CFrame.Angles(math.rad(14), 0, 0),
		},
		strike = {
			root = CFrame.new(-0.1, -0.01, -0.28) * CFrame.Angles(math.rad(-9), math.rad(-32), math.rad(-9)),
			rightHip = CFrame.Angles(math.rad(-6), 0, math.rad(5)),
			leftHip = CFrame.Angles(math.rad(13), 0, math.rad(-3)),
			rightKnee = CFrame.Angles(math.rad(13), 0, 0),
			leftKnee = CFrame.Angles(math.rad(-4), 0, 0),
		},
	},
	[3] = {
		windup = {
			root = CFrame.new(-0.04, 0.1, 0.11) * CFrame.Angles(math.rad(7), math.rad(-30), math.rad(-8)),
			rightHip = CFrame.Angles(math.rad(-12), 0, math.rad(5)),
			leftHip = CFrame.Angles(math.rad(-9), 0, math.rad(-4)),
			rightKnee = CFrame.Angles(math.rad(20), 0, 0),
			leftKnee = CFrame.Angles(math.rad(16), 0, 0),
		},
		strike = {
			root = CFrame.new(0.05, -0.05, -0.42) * CFrame.Angles(math.rad(-13), math.rad(36), math.rad(10)),
			rightHip = CFrame.Angles(math.rad(15), 0, math.rad(3)),
			leftHip = CFrame.Angles(math.rad(12), 0, math.rad(-3)),
			rightKnee = CFrame.Angles(math.rad(-7), 0, 0),
			leftKnee = CFrame.Angles(math.rad(-4), 0, 0),
		},
	},
}

-- This pose is layered after Roblox's Animator, so both Motor6D and newer
-- AnimationConstraint avatars hold the same silhouette during the reveal.
local VoidAwakeningPose = {
	overwhelmed = {
		root = CFrame.new(0, -0.1, 0.14) * CFrame.Angles(math.rad(9), math.rad(-9), math.rad(-5)),
		waist = CFrame.new(0, -0.04, 0.09) * CFrame.Angles(math.rad(17), math.rad(-14), math.rad(-4)),
		neck = CFrame.Angles(math.rad(20), math.rad(8), math.rad(5)),
		rightShoulder = CFrame.Angles(math.rad(-66), math.rad(12), math.rad(34)),
		rightElbow = CFrame.Angles(math.rad(-78), math.rad(-3), math.rad(-13)),
		rightWrist = CFrame.Angles(math.rad(3), math.rad(2), math.rad(7)),
		leftShoulder = CFrame.Angles(math.rad(-43), math.rad(-13), math.rad(-35)),
		leftElbow = CFrame.Angles(math.rad(-72), 0, math.rad(14)),
		leftWrist = CFrame.Angles(math.rad(-16), math.rad(-8), math.rad(-7)),
		rightHip = CFrame.Angles(math.rad(-6), 0, math.rad(5)),
		leftHip = CFrame.Angles(math.rad(4), 0, math.rad(-5)),
		rightKnee = CFrame.Angles(math.rad(4), 0, 0),
		leftKnee = CFrame.Angles(math.rad(6), 0, 0),
	},
	awakened = {
		root = CFrame.new(0, 0.12, -0.06) * CFrame.Angles(math.rad(-8), math.rad(3), 0),
		waist = CFrame.Angles(math.rad(10), math.rad(4), 0),
		neck = CFrame.Angles(math.rad(13), math.rad(-2), 0),
		rightShoulder = CFrame.Angles(math.rad(-108), math.rad(7), math.rad(48)),
		rightElbow = CFrame.Angles(math.rad(-22), 0, math.rad(-5)),
		rightWrist = CFrame.Angles(math.rad(-4), math.rad(1), math.rad(4)),
		leftShoulder = CFrame.Angles(math.rad(-12), math.rad(-5), math.rad(-68)),
		leftElbow = CFrame.Angles(math.rad(-4), 0, math.rad(3)),
		leftWrist = CFrame.Angles(math.rad(4), 0, math.rad(-3)),
		rightHip = CFrame.Angles(math.rad(2), 0, math.rad(3)),
		leftHip = CFrame.Angles(math.rad(-2), 0, math.rad(-3)),
		rightKnee = IDENTITY,
		leftKnee = IDENTITY,
	},
}

local Profiles = {
	BareHands = {
		profileName = "BareHands",
		timings = { windup = 0.13, strike = 0.24, finish = 0.52 },
		stance = {
			rightShoulder = CFrame.Angles(math.rad(18), math.rad(-6), math.rad(18)),
			rightElbow = CFrame.Angles(math.rad(58), 0, math.rad(-8)),
			rightWrist = CFrame.Angles(0, math.rad(3), math.rad(5)),
			leftShoulder = CFrame.Angles(math.rad(18), math.rad(6), math.rad(-18)),
			leftElbow = CFrame.Angles(math.rad(58), 0, math.rad(8)),
			leftWrist = CFrame.Angles(0, math.rad(-3), math.rad(-5)),
			waist = CFrame.Angles(math.rad(-2), 0, 0),
			neck = CFrame.Angles(math.rad(1), 0, 0),
		},
		windup = {
			rightShoulder = CFrame.Angles(math.rad(-34), math.rad(12), math.rad(54)),
			leftShoulder = CFrame.Angles(math.rad(-12), math.rad(-8), math.rad(-22)),
			waist = CFrame.new(0, -0.04, 0.07) * CFrame.Angles(0, math.rad(-24), math.rad(-4)),
			neck = CFrame.Angles(0, math.rad(12), 0),
		},
		strike = {
			rightShoulder = CFrame.Angles(math.rad(42), math.rad(-28), math.rad(-72)),
			leftShoulder = CFrame.Angles(math.rad(12), math.rad(8), math.rad(20)),
			waist = CFrame.new(0, 0, -0.12) * CFrame.Angles(math.rad(-5), math.rad(34), math.rad(6)),
			neck = CFrame.Angles(0, math.rad(-17), 0),
		},
	},
	Greatblade = {
		profileName = "Greatblade",
		timings = { windup = 0.18, strike = 0.34, finish = 0.6 },
		stance = {
			rightShoulder = CFrame.Angles(math.rad(-21), math.rad(-7), math.rad(20)),
			rightElbow = CFrame.Angles(math.rad(-46), math.rad(2), math.rad(-9)),
			rightWrist = CFrame.Angles(math.rad(2), math.rad(1), math.rad(5)),
			leftShoulder = CFrame.Angles(math.rad(-11), math.rad(6), math.rad(-14)),
			leftElbow = CFrame.Angles(math.rad(-28), math.rad(2), math.rad(8)),
			leftWrist = CFrame.Angles(0, math.rad(-2), math.rad(4)),
			waist = CFrame.Angles(math.rad(-2), math.rad(-5), math.rad(-1)),
			neck = CFrame.Angles(math.rad(1), math.rad(3), 0),
		},
		windup = {
			rightShoulder = CFrame.Angles(math.rad(-52), math.rad(14), math.rad(62)),
			rightElbow = CFrame.Angles(math.rad(-48), 0, math.rad(-16)),
			rightWrist = CFrame.Angles(math.rad(9), math.rad(3), math.rad(-13)),
			leftShoulder = CFrame.Angles(math.rad(-17), math.rad(-6), math.rad(-18)),
			leftElbow = CFrame.Angles(math.rad(-34), math.rad(3), math.rad(10)),
			waist = CFrame.new(0, -0.03, 0.06) * CFrame.Angles(math.rad(2), math.rad(-22), math.rad(-4)),
			neck = CFrame.Angles(0, math.rad(7), 0),
		},
		strike = {
			rightShoulder = CFrame.Angles(math.rad(56), math.rad(-30), math.rad(-70)),
			rightElbow = CFrame.Angles(math.rad(13), 0, math.rad(-8)),
			rightWrist = CFrame.Angles(math.rad(-8), math.rad(-7), math.rad(12)),
			leftShoulder = CFrame.Angles(math.rad(10), math.rad(7), math.rad(14)),
			leftElbow = CFrame.Angles(math.rad(-8), 0, math.rad(-4)),
			waist = CFrame.new(0, 0, -0.12) * CFrame.Angles(math.rad(-5), math.rad(31), math.rad(6)),
			neck = CFrame.Angles(0, math.rad(-13), 0),
		},
	},
	Fangblade = {
		profileName = "Fangblade",
		timings = { windup = 0.1, strike = 0.21, finish = 0.48 },
		stance = {
			rightShoulder = CFrame.Angles(math.rad(-19), math.rad(-7), math.rad(19)),
			rightElbow = CFrame.Angles(math.rad(-43), math.rad(1), math.rad(-8)),
			rightWrist = CFrame.Angles(math.rad(1), math.rad(3), math.rad(7)),
			leftShoulder = CFrame.Angles(math.rad(-6), math.rad(3), math.rad(-8)),
			leftElbow = CFrame.Angles(math.rad(-16), 0, math.rad(5)),
			waist = CFrame.Angles(math.rad(-1), math.rad(-3), math.rad(-1)),
			neck = CFrame.Angles(0, math.rad(2), 0),
		},
		windup = {
			rightShoulder = CFrame.Angles(math.rad(-48), math.rad(22), math.rad(60)),
			rightElbow = CFrame.Angles(math.rad(-62), math.rad(-2), math.rad(-17)),
			rightWrist = CFrame.Angles(math.rad(3), math.rad(10), math.rad(22)),
			leftShoulder = CFrame.Angles(math.rad(-6), math.rad(-5), math.rad(-12)),
			leftElbow = CFrame.Angles(math.rad(-15), 0, math.rad(6)),
			waist = CFrame.new(0, -0.02, 0.04) * CFrame.Angles(0, math.rad(-18), math.rad(-3)),
			neck = CFrame.Angles(0, math.rad(5), 0),
		},
		strike = {
			rightShoulder = CFrame.Angles(math.rad(51), math.rad(-34), math.rad(-66)),
			rightElbow = CFrame.Angles(math.rad(10), math.rad(2), math.rad(-7)),
			rightWrist = CFrame.Angles(math.rad(-10), math.rad(-9), math.rad(-12)),
			leftShoulder = CFrame.Angles(math.rad(7), math.rad(4), math.rad(10)),
			leftElbow = CFrame.Angles(math.rad(-5), 0, math.rad(-3)),
			waist = CFrame.new(0, 0, -0.1) * CFrame.Angles(math.rad(-4), math.rad(28), math.rad(5)),
			neck = CFrame.Angles(0, math.rad(-11), 0),
		},
	},
	Needle = {
		profileName = "Needle",
		timings = { windup = 0.08, strike = 0.17, finish = 0.43 },
		stance = {
			rightShoulder = CFrame.Angles(math.rad(-18), math.rad(-6), math.rad(18)),
			rightElbow = CFrame.Angles(math.rad(-42), 0, math.rad(-8)),
			rightWrist = CFrame.Angles(math.rad(2), math.rad(2), math.rad(6)),
			leftShoulder = CFrame.Angles(math.rad(-4), math.rad(2), math.rad(-5)),
			leftElbow = CFrame.Angles(math.rad(-8), 0, math.rad(3)),
			waist = CFrame.Angles(0, math.rad(-5), math.rad(-1)),
			neck = CFrame.Angles(0, math.rad(3), 0),
		},
		windup = {
			rightShoulder = CFrame.Angles(math.rad(-45), math.rad(12), math.rad(25)),
			rightElbow = CFrame.Angles(math.rad(-70), 0, math.rad(-16)),
			rightWrist = CFrame.Angles(math.rad(-90), 0, 0),
			leftShoulder = CFrame.Angles(math.rad(-22), math.rad(-5), math.rad(-24)),
			leftElbow = CFrame.Angles(math.rad(-58), 0, math.rad(9)),
			waist = CFrame.new(0, -0.02, 0.06) * CFrame.Angles(math.rad(1), math.rad(-14), math.rad(-2)),
			neck = CFrame.Angles(0, math.rad(7), 0),
		},
		strike = {
			rightShoulder = CFrame.Angles(math.rad(74), math.rad(-5), math.rad(-7)),
			rightElbow = CFrame.Angles(math.rad(-3), 0, 0),
			rightWrist = CFrame.Angles(math.rad(-90), 0, 0),
			leftShoulder = CFrame.Angles(math.rad(-25), math.rad(6), math.rad(-28)),
			leftElbow = CFrame.Angles(math.rad(-64), 0, math.rad(10)),
			waist = CFrame.new(0, 0, -0.14) * CFrame.Angles(math.rad(-6), math.rad(10), math.rad(2)),
			neck = CFrame.Angles(math.rad(4), math.rad(-5), 0),
		},
	},
}

Profiles.Spear = {
	profileName = "Spear",
	timings = { windup = 0.12, strike = 0.25, finish = 0.52 },
	stance = {
		rightShoulder = CFrame.Angles(math.rad(-20), math.rad(-10), math.rad(22)),
		rightElbow = CFrame.Angles(math.rad(-52), math.rad(3), math.rad(-9)),
		rightWrist = CFrame.Angles(math.rad(3), math.rad(2), math.rad(5)),
		leftShoulder = CFrame.Angles(math.rad(-28), math.rad(12), math.rad(-22)),
		leftElbow = CFrame.Angles(math.rad(-48), math.rad(-4), math.rad(10)),
		waist = CFrame.Angles(math.rad(-2), math.rad(-9), 0),
		neck = CFrame.Angles(0, math.rad(5), 0),
	},
	windup = {
		rightShoulder = CFrame.Angles(math.rad(-38), math.rad(10), math.rad(20)),
		rightElbow = CFrame.Angles(math.rad(-62), 0, math.rad(-12)),
		rightWrist = CFrame.Angles(0, math.rad(-180), math.rad(45)),
		leftShoulder = CFrame.Angles(math.rad(-32), math.rad(-8), math.rad(-24)),
		leftElbow = CFrame.Angles(math.rad(-58), 0, math.rad(12)),
		waist = CFrame.new(0, -0.02, 0.09) * CFrame.Angles(0, math.rad(-18), math.rad(-3)),
		neck = CFrame.Angles(0, math.rad(9), 0),
	},
	strike = {
		rightShoulder = CFrame.Angles(math.rad(70), math.rad(-4), math.rad(-7)),
		rightElbow = CFrame.Angles(math.rad(-5), 0, 0),
		rightWrist = CFrame.Angles(math.rad(-180), math.rad(135), math.rad(45)),
		leftShoulder = CFrame.Angles(math.rad(42), math.rad(7), math.rad(18)),
		leftElbow = CFrame.Angles(math.rad(-48), 0, math.rad(-8)),
		leftWrist = CFrame.Angles(0, math.rad(5), math.rad(4)),
		waist = CFrame.new(0, 0, -0.2) * CFrame.Angles(math.rad(-9), math.rad(9), math.rad(2)),
		neck = CFrame.Angles(math.rad(5), math.rad(-4), 0),
	},
}

Profiles.Katana = {
	profileName = "Katana",
	timings = { windup = 0.18, strike = 0.42, finish = 0.72 },
	stance = {
		-- Positive elbow flexion keeps both forearms in front of the R15 torso.
		-- Negative flexion made the recovered guard fold behind the character.
		rightShoulder = CFrame.Angles(math.rad(16), math.rad(-6), math.rad(15)),
		rightElbow = CFrame.Angles(math.rad(30), 0, math.rad(-7)),
		rightWrist = CFrame.Angles(math.rad(1), math.rad(3), math.rad(3)),
		leftShoulder = CFrame.Angles(math.rad(30), math.rad(6), math.rad(-12)),
		leftElbow = CFrame.Angles(math.rad(42), 0, math.rad(6)),
		leftWrist = CFrame.Angles(0, math.rad(-2), math.rad(-2)),
		waist = CFrame.Angles(math.rad(-1), math.rad(-6), math.rad(-1)),
		neck = CFrame.Angles(math.rad(1), math.rad(3), 0),
	},
	windup = {
		root = CFrame.new(-0.03, -0.01, 0.05) * CFrame.Angles(math.rad(1), math.rad(-16), math.rad(-2)),
		rightShoulder = CFrame.Angles(math.rad(-54), math.rad(16), math.rad(48)),
		rightElbow = CFrame.Angles(math.rad(-58), math.rad(-2), math.rad(-12)),
		rightWrist = CFrame.Angles(math.rad(4), math.rad(7), math.rad(8)),
		leftShoulder = CFrame.Angles(math.rad(-13), math.rad(8), math.rad(-16)),
		leftElbow = CFrame.Angles(math.rad(-48), 0, math.rad(7)),
		leftWrist = CFrame.Angles(math.rad(1), math.rad(-2), math.rad(-3)),
		waist = CFrame.new(0, -0.01, 0.04) * CFrame.Angles(math.rad(1), math.rad(-23), math.rad(-3)),
		neck = CFrame.Angles(math.rad(-1), math.rad(10), 0),
		rightHip = CFrame.Angles(math.rad(-4), 0, math.rad(3)),
		leftHip = CFrame.Angles(math.rad(4), 0, math.rad(-3)),
		rightKnee = CFrame.Angles(math.rad(6), 0, 0),
	},
	strike = {
		root = CFrame.new(0.07, -0.01, -0.2) * CFrame.Angles(math.rad(-6), math.rad(26), math.rad(5)),
		rightShoulder = CFrame.Angles(math.rad(40), math.rad(-20), math.rad(-38)),
		rightElbow = CFrame.Angles(math.rad(-4), 0, math.rad(-4)),
		rightWrist = CFrame.Angles(math.rad(-7), math.rad(-5), math.rad(5)),
		leftShoulder = CFrame.Angles(math.rad(5), math.rad(-3), math.rad(-7)),
		leftElbow = CFrame.Angles(math.rad(-36), 0, math.rad(5)),
		leftWrist = CFrame.Angles(math.rad(-2), math.rad(-2), math.rad(2)),
		waist = CFrame.new(0, 0, -0.15) * CFrame.Angles(math.rad(-7), math.rad(31), math.rad(6)),
		neck = CFrame.Angles(math.rad(4), math.rad(-14), 0),
		rightHip = CFrame.Angles(math.rad(7), 0, math.rad(3)),
		leftHip = CFrame.Angles(math.rad(-5), 0, math.rad(-3)),
		leftKnee = CFrame.Angles(math.rad(6), 0, 0),
	},
	followThrough = {
		root = CFrame.new(0.08, -0.01, -0.22) * CFrame.Angles(math.rad(-7), math.rad(33), math.rad(6)),
		rightShoulder = CFrame.Angles(math.rad(52), math.rad(-25), math.rad(-50)),
		rightElbow = CFrame.Angles(math.rad(10), 0, math.rad(-6)),
		rightWrist = CFrame.Angles(math.rad(-11), math.rad(-8), math.rad(8)),
		leftShoulder = CFrame.Angles(math.rad(8), math.rad(-4), math.rad(-9)),
		leftElbow = CFrame.Angles(math.rad(-30), 0, math.rad(4)),
		leftWrist = CFrame.Angles(math.rad(-3), math.rad(-2), math.rad(2)),
		waist = CFrame.new(0, 0, -0.17) * CFrame.Angles(math.rad(-8), math.rad(38), math.rad(7)),
		neck = CFrame.Angles(math.rad(5), math.rad(-16), 0),
		rightHip = CFrame.Angles(math.rad(8), 0, math.rad(3)),
		leftHip = CFrame.Angles(math.rad(-6), 0, math.rad(-3)),
		leftKnee = CFrame.Angles(math.rad(7), 0, 0),
	},
}

Profiles.Gauntlet = {
	profileName = "Gauntlet",
	timings = { windup = 0.11, strike = 0.23, finish = 0.5 },
	stance = {
		rightShoulder = CFrame.Angles(math.rad(18), math.rad(-8), math.rad(18)),
		rightElbow = CFrame.Angles(math.rad(62), 0, math.rad(-8)),
		rightWrist = CFrame.Angles(0, math.rad(4), math.rad(4)),
		leftShoulder = CFrame.Angles(math.rad(18), math.rad(8), math.rad(-18)),
		leftElbow = CFrame.Angles(math.rad(62), 0, math.rad(8)),
		leftWrist = CFrame.Angles(0, math.rad(-4), math.rad(-4)),
		waist = CFrame.Angles(math.rad(-2), 0, 0),
		neck = CFrame.Angles(math.rad(1), 0, 0),
	},
	windup = {
		rightShoulder = CFrame.Angles(math.rad(8), math.rad(18), math.rad(42)),
		rightElbow = CFrame.Angles(math.rad(88), 0, math.rad(-16)),
		leftShoulder = CFrame.Angles(math.rad(22), math.rad(-8), math.rad(-20)),
		leftElbow = CFrame.Angles(math.rad(64), 0, math.rad(8)),
		waist = CFrame.new(0, -0.04, 0.08) * CFrame.Angles(0, math.rad(-26), math.rad(-5)),
		neck = CFrame.Angles(0, math.rad(12), 0),
	},
	strike = {
		rightShoulder = CFrame.Angles(math.rad(72), math.rad(-20), math.rad(-35)),
		rightElbow = CFrame.Angles(math.rad(8), 0, math.rad(-4)),
		leftShoulder = CFrame.Angles(math.rad(20), math.rad(7), math.rad(-18)),
		leftElbow = CFrame.Angles(math.rad(58), 0, math.rad(8)),
		waist = CFrame.new(0, 0, -0.2) * CFrame.Angles(math.rad(-8), math.rad(31), math.rad(7)),
		neck = CFrame.Angles(0, math.rad(-14), 0),
	},
}

Profiles.Bow = {
	profileName = "Bow",
	timings = { windup = 0.12, strike = 0.23, finish = 0.46 },
	stance = {
		rightShoulder = CFrame.Angles(math.rad(-10), math.rad(-6), math.rad(14)),
		rightElbow = CFrame.Angles(math.rad(-28), 0, math.rad(-6)),
		rightWrist = CFrame.Angles(0, math.rad(5), math.rad(3)),
		leftShoulder = CFrame.Angles(math.rad(-16), math.rad(6), math.rad(-24)),
		leftElbow = CFrame.Angles(math.rad(-38), 0, math.rad(8)),
		leftWrist = CFrame.Angles(0, math.rad(-5), math.rad(-4)),
		waist = CFrame.Angles(math.rad(-1), math.rad(6), 0),
		neck = CFrame.Angles(0, math.rad(-4), 0),
	},
	windup = {
		rightShoulder = CFrame.Angles(math.rad(-27), math.rad(-27), math.rad(-86)),
		rightElbow = CFrame.Angles(math.rad(-112), 0, math.rad(-2)),
		rightWrist = CFrame.Angles(0, math.rad(8), math.rad(5)),
		leftShoulder = CFrame.Angles(math.rad(82), math.rad(8), math.rad(8)),
		leftElbow = CFrame.Angles(math.rad(-7), 0, 0),
		leftWrist = CFrame.Angles(0, math.rad(-5), math.rad(-3)),
		waist = CFrame.new(0, -0.02, 0.03) * CFrame.Angles(0, math.rad(16), math.rad(2)),
		neck = CFrame.Angles(math.rad(-1), math.rad(-9), 0),
	},
	strike = {
		rightShoulder = CFrame.Angles(math.rad(-15), math.rad(-10), math.rad(-65)),
		rightElbow = CFrame.Angles(math.rad(-55), 0, math.rad(-3)),
		rightWrist = CFrame.Angles(0, math.rad(-6), math.rad(-3)),
		leftShoulder = CFrame.Angles(math.rad(80), math.rad(8), math.rad(8)),
		leftElbow = CFrame.Angles(math.rad(-4), 0, 0),
		leftWrist = CFrame.Angles(0, math.rad(6), math.rad(3)),
		waist = CFrame.new(0, 0, -0.08) * CFrame.Angles(math.rad(-2), math.rad(-8), math.rad(-1)),
		neck = CFrame.Angles(0, math.rad(4), 0),
	},
}

local AnimationTuning = {
	BareHands = {
		stanceWeight = 1,
		movingStanceWeight = 0.72,
		bodyWeight = 1,
		rootReach = 0.09,
		followStrength = 0.85,
		followDuration = 0.06,
		impactHold = 0.025,
		attackStrength = 0.92,
		coreAttackStrength = 0.5,
		lowerAttackStrength = 0.38,
	},
	Greatblade = {
		stanceWeight = 0.68,
		movingStanceWeight = 0.34,
		bodyWeight = 1.18,
		rootReach = 0.1,
		followStrength = 1.22,
		followDuration = 0.115,
		impactHold = 0.05,
		attackStrength = 0.95,
		coreAttackStrength = 0.62,
		lowerAttackStrength = 0.5,
	},
	Fangblade = {
		stanceWeight = 0.56,
		movingStanceWeight = 0.28,
		bodyWeight = 0.95,
		rootReach = 0.1,
		followStrength = 1.05,
		followDuration = 0.07,
		impactHold = 0.025,
		attackStrength = 0.9,
		coreAttackStrength = 0.52,
		lowerAttackStrength = 0.38,
	},
	Needle = {
		stanceWeight = 0.5,
		movingStanceWeight = 0.22,
		bodyWeight = 0.84,
		rootReach = 0.19,
		followStrength = 0.58,
		followDuration = 0.045,
		impactHold = 0.018,
		attackStrength = 0.88,
		coreAttackStrength = 0.48,
		lowerAttackStrength = 0.35,
	},
	Spear = {
		stanceWeight = 0.66,
		movingStanceWeight = 0.42,
		bodyWeight = 1.05,
		rootReach = 0.24,
		followStrength = 0.78,
		followDuration = 0.085,
		impactHold = 0.03,
		attackStrength = 0.92,
		coreAttackStrength = 0.58,
		lowerAttackStrength = 0.44,
	},
	Katana = {
		stanceWeight = 0.58,
		movingStanceWeight = 0.3,
		bodyWeight = 1.06,
		rootReach = 0.18,
		followStrength = 0.88,
		followDuration = 0.12,
		impactHold = 0.018,
		attackStrength = 0.96,
		coreAttackStrength = 0.72,
		lowerAttackStrength = 0.54,
	},
	Gauntlet = {
		stanceWeight = 0.72,
		movingStanceWeight = 0.46,
		bodyWeight = 1.12,
		rootReach = 0.14,
		followStrength = 0.82,
		followDuration = 0.055,
		impactHold = 0.035,
		attackStrength = 0.96,
		coreAttackStrength = 0.64,
		lowerAttackStrength = 0.48,
	},
	Bow = {
		stanceWeight = 0.52,
		movingStanceWeight = 0.32,
		bodyWeight = 0.72,
		rootReach = 0.035,
		followStrength = 0.25,
		followDuration = 0.04,
		impactHold = 0.018,
		attackStrength = 0.86,
		coreAttackStrength = 0.38,
		lowerAttackStrength = 0.22,
	},
}

local ComboVariants = {
	BareHands = {
		[2] = {
			timings = { windup = 0.11, strike = 0.22, finish = 0.48 },
			windup = {
				rightShoulder = CFrame.Angles(math.rad(-8), math.rad(8), math.rad(18)),
				leftShoulder = CFrame.Angles(math.rad(-42), math.rad(-14), math.rad(-52)),
				waist = CFrame.Angles(0, math.rad(24), math.rad(3)),
				neck = CFrame.Angles(0, math.rad(-11), 0),
			},
			strike = {
				rightShoulder = CFrame.Angles(math.rad(12), math.rad(-5), math.rad(-20)),
				leftShoulder = CFrame.Angles(math.rad(48), math.rad(28), math.rad(68)),
				waist = CFrame.new(0, 0, -0.1) * CFrame.Angles(math.rad(-4), math.rad(-32), math.rad(-5)),
				neck = CFrame.Angles(0, math.rad(15), 0),
			},
		},
		[3] = {
			timings = { windup = 0.16, strike = 0.3, finish = 0.64 },
			windup = {
				rightShoulder = CFrame.Angles(math.rad(-68), math.rad(4), math.rad(28)),
				leftShoulder = CFrame.Angles(math.rad(-34), math.rad(-6), math.rad(-24)),
				waist = CFrame.Angles(math.rad(4), math.rad(-12), 0),
				neck = CFrame.Angles(math.rad(-4), math.rad(7), 0),
			},
			strike = {
				rightShoulder = CFrame.Angles(math.rad(55), math.rad(-12), math.rad(-34)),
				leftShoulder = CFrame.Angles(math.rad(24), math.rad(8), math.rad(18)),
				waist = CFrame.new(0, 0, -0.18) * CFrame.Angles(math.rad(-9), math.rad(18), math.rad(3)),
				neck = CFrame.Angles(math.rad(5), math.rad(-8), 0),
			},
		},
	},
	Greatblade = {
		[2] = {
			timings = { windup = 0.16, strike = 0.31, finish = 0.57 },
			windup = {
				rightShoulder = CFrame.Angles(math.rad(-29), math.rad(-23), math.rad(-38)),
				rightElbow = CFrame.Angles(math.rad(-38), math.rad(2), math.rad(8)),
				rightWrist = CFrame.Angles(math.rad(4), math.rad(-5), math.rad(12)),
				leftShoulder = CFrame.Angles(math.rad(-15), math.rad(7), math.rad(20)),
				leftElbow = CFrame.Angles(math.rad(-24), 0, math.rad(-8)),
				waist = CFrame.Angles(0, math.rad(18), math.rad(3)),
				neck = CFrame.Angles(0, math.rad(-8), 0),
			},
			strike = {
				rightShoulder = CFrame.Angles(math.rad(46), math.rad(24), math.rad(54)),
				rightElbow = CFrame.Angles(math.rad(6), 0, math.rad(10)),
				rightWrist = CFrame.Angles(math.rad(-6), math.rad(5), math.rad(-7)),
				leftShoulder = CFrame.Angles(math.rad(9), math.rad(-7), math.rad(-15)),
				leftElbow = CFrame.Angles(math.rad(-7), 0, math.rad(4)),
				waist = CFrame.new(0, 0, -0.11) * CFrame.Angles(math.rad(-4), math.rad(-27), math.rad(-4)),
				neck = CFrame.Angles(0, math.rad(12), 0),
			},
		},
		[3] = {
			timings = { windup = 0.22, strike = 0.39, finish = 0.7 },
			windup = {
				rightShoulder = CFrame.Angles(math.rad(-86), math.rad(5), math.rad(17)),
				rightElbow = CFrame.Angles(math.rad(-42), 0, math.rad(-9)),
				rightWrist = CFrame.Angles(math.rad(8), 0, math.rad(-5)),
				leftShoulder = CFrame.Angles(math.rad(-42), math.rad(-4), math.rad(-18)),
				leftElbow = CFrame.Angles(math.rad(-38), math.rad(2), math.rad(9)),
				waist = CFrame.Angles(math.rad(5), math.rad(-8), 0),
				neck = CFrame.Angles(math.rad(-5), math.rad(4), 0),
			},
			strike = {
				rightShoulder = CFrame.Angles(math.rad(67), math.rad(-8), math.rad(-18)),
				rightElbow = CFrame.Angles(math.rad(12), 0, math.rad(-5)),
				rightWrist = CFrame.Angles(math.rad(-9), 0, math.rad(5)),
				leftShoulder = CFrame.Angles(math.rad(31), math.rad(5), math.rad(13)),
				leftElbow = CFrame.Angles(math.rad(-5), 0, math.rad(-3)),
				waist = CFrame.new(0, 0, -0.2) * CFrame.Angles(math.rad(-11), math.rad(11), math.rad(2)),
				neck = CFrame.Angles(math.rad(7), math.rad(-5), 0),
			},
		},
	},
	Fangblade = {
		[2] = {
			timings = { windup = 0.09, strike = 0.19, finish = 0.44 },
			windup = {
				rightShoulder = CFrame.Angles(math.rad(-25), math.rad(-27), math.rad(-38)),
				rightElbow = CFrame.Angles(math.rad(-46), math.rad(2), math.rad(10)),
				rightWrist = CFrame.Angles(0, math.rad(-7), math.rad(-16)),
				leftShoulder = CFrame.Angles(math.rad(-8), math.rad(5), math.rad(14)),
				waist = CFrame.Angles(0, math.rad(16), math.rad(3)),
				neck = CFrame.Angles(0, math.rad(-8), 0),
			},
			strike = {
				rightShoulder = CFrame.Angles(math.rad(43), math.rad(27), math.rad(51)),
				rightElbow = CFrame.Angles(math.rad(4), math.rad(-2), math.rad(8)),
				rightWrist = CFrame.Angles(math.rad(-7), math.rad(8), math.rad(9)),
				leftShoulder = CFrame.Angles(math.rad(8), math.rad(-4), math.rad(-10)),
				waist = CFrame.new(0, 0, -0.12) * CFrame.Angles(math.rad(-4), math.rad(-24), math.rad(-4)),
				neck = CFrame.Angles(0, math.rad(11), 0),
			},
		},
		[3] = {
			timings = { windup = 0.14, strike = 0.26, finish = 0.58 },
			windup = {
				rightShoulder = CFrame.Angles(math.rad(-62), math.rad(14), math.rad(42)),
				rightElbow = CFrame.Angles(math.rad(-58), math.rad(-2), math.rad(-17)),
				rightWrist = CFrame.Angles(math.rad(5), math.rad(9), math.rad(18)),
				leftShoulder = CFrame.Angles(math.rad(-18), math.rad(-8), math.rad(-20)),
				waist = CFrame.Angles(math.rad(3), math.rad(-14), math.rad(-2)),
				neck = CFrame.Angles(math.rad(-3), math.rad(7), 0),
			},
			strike = {
				rightShoulder = CFrame.Angles(math.rad(58), math.rad(-30), math.rad(-49)),
				rightElbow = CFrame.Angles(math.rad(12), math.rad(2), math.rad(-7)),
				rightWrist = CFrame.Angles(math.rad(-9), math.rad(-8), math.rad(-8)),
				leftShoulder = CFrame.Angles(math.rad(17), math.rad(8), math.rad(16)),
				waist = CFrame.new(0, 0, -0.19) * CFrame.Angles(math.rad(-8), math.rad(28), math.rad(5)),
				neck = CFrame.Angles(math.rad(5), math.rad(-12), 0),
			},
		},
	},
	Needle = {
		[2] = {
			timings = { windup = 0.08, strike = 0.17, finish = 0.41 },
			windup = {
				rightShoulder = CFrame.Angles(math.rad(-32), math.rad(-8), math.rad(-18)),
				rightElbow = CFrame.Angles(math.rad(-60), 0, math.rad(-13)),
				rightWrist = CFrame.Angles(math.rad(-82), math.rad(-4), 0),
				leftShoulder = CFrame.Angles(math.rad(-20), math.rad(5), math.rad(22)),
				waist = CFrame.Angles(0, math.rad(14), math.rad(2)),
				neck = CFrame.Angles(0, math.rad(-7), 0),
			},
			strike = {
				rightShoulder = CFrame.Angles(math.rad(70), math.rad(10), math.rad(12)),
				rightElbow = CFrame.Angles(math.rad(-5), 0, 0),
				rightWrist = CFrame.Angles(math.rad(-90), 0, 0),
				leftShoulder = CFrame.Angles(math.rad(-24), math.rad(-6), math.rad(27)),
				leftElbow = CFrame.Angles(math.rad(-62), 0, math.rad(-10)),
				waist = CFrame.new(0, 0, -0.12) * CFrame.Angles(math.rad(-4), math.rad(-18), math.rad(-3)),
				neck = CFrame.Angles(0, math.rad(9), 0),
			},
		},
		[3] = {
			timings = { windup = 0.12, strike = 0.22, finish = 0.52 },
			windup = {
				rightShoulder = CFrame.Angles(math.rad(-58), math.rad(14), math.rad(28)),
				rightElbow = CFrame.Angles(math.rad(-78), 0, math.rad(-17)),
				rightWrist = CFrame.Angles(math.rad(-90), 0, 0),
				leftShoulder = CFrame.Angles(math.rad(-28), math.rad(-6), math.rad(-26)),
				leftElbow = CFrame.Angles(math.rad(-68), 0, math.rad(11)),
				waist = CFrame.Angles(math.rad(2), math.rad(-9), math.rad(-2)),
				neck = CFrame.Angles(math.rad(-2), math.rad(5), 0),
			},
			strike = {
				rightShoulder = CFrame.Angles(math.rad(82), math.rad(-5), math.rad(-8)),
				rightElbow = CFrame.Angles(math.rad(-3), 0, 0),
				rightWrist = CFrame.Angles(math.rad(-90), 0, 0),
				leftShoulder = CFrame.Angles(math.rad(-25), math.rad(6), math.rad(-28)),
				leftElbow = CFrame.Angles(math.rad(-64), 0, math.rad(10)),
				waist = CFrame.new(0, 0, -0.22) * CFrame.Angles(math.rad(-9), math.rad(10), math.rad(2)),
				neck = CFrame.Angles(math.rad(5), math.rad(-7), 0),
			},
		},
	},
	Spear = {
		[2] = {
			timings = { windup = 0.1, strike = 0.22, finish = 0.49 },
			windup = {
				root = CFrame.new(0.08, 0, 0.05) * CFrame.Angles(0, math.rad(28), math.rad(4)),
				rightShoulder = CFrame.Angles(math.rad(-38), math.rad(-30), math.rad(-45)),
				rightElbow = CFrame.Angles(math.rad(-55), math.rad(2), math.rad(10)),
				rightWrist = CFrame.Angles(math.rad(3), math.rad(-8), math.rad(-10)),
				leftShoulder = CFrame.Angles(math.rad(-30), math.rad(18), math.rad(34)),
				leftElbow = CFrame.Angles(math.rad(-52), math.rad(-2), math.rad(-10)),
				leftWrist = CFrame.Angles(0, math.rad(7), math.rad(8)),
				waist = CFrame.Angles(0, math.rad(28), math.rad(4)),
				neck = CFrame.Angles(0, math.rad(-13), 0),
				rightHip = CFrame.Angles(math.rad(7), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(-5), 0, math.rad(-3)),
			},
			strike = {
				root = CFrame.new(-0.1, 0, -0.16) * CFrame.Angles(math.rad(-4), math.rad(-40), math.rad(-6)),
				rightShoulder = CFrame.Angles(math.rad(38), math.rad(30), math.rad(56)),
				rightElbow = CFrame.Angles(math.rad(2), 0, math.rad(8)),
				rightWrist = CFrame.Angles(math.rad(-5), math.rad(8), math.rad(12)),
				leftShoulder = CFrame.Angles(math.rad(22), math.rad(-18), math.rad(-30)),
				leftElbow = CFrame.Angles(math.rad(-8), 0, math.rad(7)),
				leftWrist = CFrame.Angles(0, math.rad(-6), math.rad(-7)),
				waist = CFrame.new(0, 0, -0.12) * CFrame.Angles(math.rad(-5), math.rad(-42), math.rad(-6)),
				neck = CFrame.Angles(0, math.rad(17), 0),
				rightHip = CFrame.Angles(math.rad(-5), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(9), 0, math.rad(-3)),
			},
		},
		[3] = {
			timings = { windup = 0.16, strike = 0.3, finish = 0.62 },
			impactHold = 0.045,
			windup = {
				root = CFrame.new(-0.04, -0.04, 0.11) * CFrame.Angles(math.rad(5), math.rad(-18), math.rad(-3)),
				rightShoulder = CFrame.Angles(math.rad(-48), math.rad(12), math.rad(24)),
				rightElbow = CFrame.Angles(math.rad(-68), 0, math.rad(-13)),
				rightWrist = CFrame.Angles(0, math.rad(-180), math.rad(45)),
				leftShoulder = CFrame.Angles(math.rad(-38), math.rad(-9), math.rad(-27)),
				leftElbow = CFrame.Angles(math.rad(-62), 0, math.rad(13)),
				leftWrist = CFrame.Angles(0, math.rad(-5), math.rad(-7)),
				waist = CFrame.Angles(math.rad(5), math.rad(-18), math.rad(-3)),
				neck = CFrame.Angles(math.rad(-4), math.rad(9), 0),
				rightHip = CFrame.Angles(math.rad(-8), 0, math.rad(4)),
				leftHip = CFrame.Angles(math.rad(8), 0, math.rad(-4)),
				rightKnee = CFrame.Angles(math.rad(12), 0, 0),
			},
			strike = {
				root = CFrame.new(0.04, -0.03, -0.36) * CFrame.Angles(math.rad(-10), math.rad(12), math.rad(3)),
				rightShoulder = CFrame.Angles(math.rad(78), math.rad(-4), math.rad(-7)),
				rightElbow = CFrame.Angles(math.rad(-5), 0, 0),
				rightWrist = CFrame.Angles(math.rad(-180), math.rad(135), math.rad(45)),
				leftShoulder = CFrame.Angles(math.rad(42), math.rad(7), math.rad(18)),
				leftElbow = CFrame.Angles(math.rad(-48), 0, math.rad(-8)),
				leftWrist = CFrame.Angles(0, math.rad(5), math.rad(4)),
				waist = CFrame.new(0, 0, -0.24) * CFrame.Angles(math.rad(-12), math.rad(9), math.rad(3)),
				neck = CFrame.Angles(math.rad(6), math.rad(-5), 0),
				rightHip = CFrame.Angles(math.rad(12), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(-7), 0, math.rad(-3)),
				leftKnee = CFrame.Angles(math.rad(10), 0, 0),
			},
		},
	},
	Katana = {
		[2] = {
			timings = { windup = 0.17, strike = 0.4, finish = 0.69 },
			windup = {
				root = CFrame.new(0.04, -0.01, 0.05) * CFrame.Angles(math.rad(1), math.rad(21), math.rad(3)),
				rightShoulder = CFrame.Angles(math.rad(-30), math.rad(-22), math.rad(-38)),
				rightElbow = CFrame.Angles(math.rad(-50), math.rad(2), math.rad(9)),
				rightWrist = CFrame.Angles(math.rad(2), math.rad(-7), math.rad(-9)),
				leftShoulder = CFrame.Angles(math.rad(-8), math.rad(5), math.rad(-10)),
				leftElbow = CFrame.Angles(math.rad(-44), 0, math.rad(6)),
				leftWrist = CFrame.Angles(math.rad(1), math.rad(-2), math.rad(-2)),
				waist = CFrame.new(0, -0.01, 0.03) * CFrame.Angles(math.rad(1), math.rad(25), math.rad(4)),
				neck = CFrame.Angles(math.rad(-1), math.rad(-12), 0),
				rightHip = CFrame.Angles(math.rad(5), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(-4), 0, math.rad(-3)),
				leftKnee = CFrame.Angles(math.rad(6), 0, 0),
			},
			strike = {
				root = CFrame.new(-0.08, -0.01, -0.19) * CFrame.Angles(math.rad(-6), math.rad(-30), math.rad(-5)),
				rightShoulder = CFrame.Angles(math.rad(38), math.rad(23), math.rad(45)),
				rightElbow = CFrame.Angles(math.rad(4), math.rad(-1), math.rad(6)),
				rightWrist = CFrame.Angles(math.rad(-7), math.rad(6), math.rad(7)),
				leftShoulder = CFrame.Angles(math.rad(-4), math.rad(3), math.rad(7)),
				leftElbow = CFrame.Angles(math.rad(-34), 0, math.rad(5)),
				leftWrist = CFrame.Angles(math.rad(-2), math.rad(-2), math.rad(2)),
				waist = CFrame.new(0, 0, -0.14) * CFrame.Angles(math.rad(-6), math.rad(-35), math.rad(-6)),
				neck = CFrame.Angles(math.rad(4), math.rad(16), 0),
				rightHip = CFrame.Angles(math.rad(-5), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(7), 0, math.rad(-3)),
				rightKnee = CFrame.Angles(math.rad(6), 0, 0),
			},
			followThrough = {
				root = CFrame.new(-0.09, -0.01, -0.21) * CFrame.Angles(math.rad(-7), math.rad(-37), math.rad(-6)),
				rightShoulder = CFrame.Angles(math.rad(48), math.rad(28), math.rad(56)),
				rightElbow = CFrame.Angles(math.rad(10), 0, math.rad(8)),
				rightWrist = CFrame.Angles(math.rad(-10), math.rad(9), math.rad(10)),
				leftShoulder = CFrame.Angles(math.rad(-7), math.rad(4), math.rad(10)),
				leftElbow = CFrame.Angles(math.rad(-28), 0, math.rad(4)),
				leftWrist = CFrame.Angles(math.rad(-3), math.rad(-2), math.rad(2)),
				waist = CFrame.new(0, 0, -0.16) * CFrame.Angles(math.rad(-7), math.rad(-42), math.rad(-7)),
				neck = CFrame.Angles(math.rad(5), math.rad(18), 0),
				rightHip = CFrame.Angles(math.rad(-6), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(8), 0, math.rad(-3)),
				rightKnee = CFrame.Angles(math.rad(7), 0, 0),
			},
		},
		[3] = {
			timings = { windup = 0.26, strike = 0.58, finish = 0.94 },
			impactHold = 0.03,
			windup = {
				root = CFrame.new(-0.02, -0.05, 0.08) * CFrame.Angles(math.rad(4), math.rad(-8), math.rad(-2)),
				rightShoulder = CFrame.Angles(math.rad(-82), math.rad(4), math.rad(20)),
				rightElbow = CFrame.Angles(math.rad(-58), 0, math.rad(-11)),
				rightWrist = CFrame.Angles(math.rad(6), math.rad(2), math.rad(-4)),
				leftShoulder = CFrame.Angles(math.rad(-18), math.rad(7), math.rad(-20)),
				leftElbow = CFrame.Angles(math.rad(-50), 0, math.rad(8)),
				leftWrist = CFrame.Angles(math.rad(2), math.rad(-2), math.rad(3)),
				waist = CFrame.new(0, -0.02, 0.05) * CFrame.Angles(math.rad(5), math.rad(-10), math.rad(-2)),
				neck = CFrame.Angles(math.rad(-4), math.rad(5), 0),
				rightHip = CFrame.Angles(math.rad(-6), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(-5), 0, math.rad(-3)),
				rightKnee = CFrame.Angles(math.rad(9), 0, 0),
				leftKnee = CFrame.Angles(math.rad(8), 0, 0),
			},
			strike = {
				root = CFrame.new(0.04, -0.02, -0.32) * CFrame.Angles(math.rad(-11), math.rad(14), math.rad(3)),
				rightShoulder = CFrame.Angles(math.rad(58), math.rad(-8), math.rad(-22)),
				rightElbow = CFrame.Angles(math.rad(4), 0, math.rad(-3)),
				rightWrist = CFrame.Angles(math.rad(-10), math.rad(-2), math.rad(5)),
				leftShoulder = CFrame.Angles(math.rad(7), math.rad(-3), math.rad(-7)),
				leftElbow = CFrame.Angles(math.rad(-34), 0, math.rad(5)),
				leftWrist = CFrame.Angles(math.rad(-3), math.rad(-2), math.rad(2)),
				waist = CFrame.new(0, 0, -0.22) * CFrame.Angles(math.rad(-12), math.rad(16), math.rad(4)),
				neck = CFrame.Angles(math.rad(7), math.rad(-8), 0),
				rightHip = CFrame.Angles(math.rad(10), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(8), 0, math.rad(-3)),
				rightKnee = CFrame.Angles(math.rad(-3), 0, 0),
				leftKnee = CFrame.Angles(math.rad(-2), 0, 0),
			},
			followThrough = {
				root = CFrame.new(0.05, -0.02, -0.38) * CFrame.Angles(math.rad(-14), math.rad(19), math.rad(4)),
				rightShoulder = CFrame.Angles(math.rad(72), math.rad(-12), math.rad(-30)),
				rightElbow = CFrame.Angles(math.rad(12), 0, math.rad(-5)),
				rightWrist = CFrame.Angles(math.rad(-14), math.rad(-4), math.rad(8)),
				leftShoulder = CFrame.Angles(math.rad(10), math.rad(-4), math.rad(-9)),
				leftElbow = CFrame.Angles(math.rad(-28), 0, math.rad(4)),
				leftWrist = CFrame.Angles(math.rad(-4), math.rad(-2), math.rad(2)),
				waist = CFrame.new(0, 0, -0.25) * CFrame.Angles(math.rad(-15), math.rad(21), math.rad(5)),
				neck = CFrame.Angles(math.rad(8), math.rad(-10), 0),
				rightHip = CFrame.Angles(math.rad(11), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(9), 0, math.rad(-3)),
				rightKnee = CFrame.Angles(math.rad(-4), 0, 0),
				leftKnee = CFrame.Angles(math.rad(-3), 0, 0),
			},
		},
	},
	Gauntlet = {
		[2] = {
			timings = { windup = 0.09, strike = 0.19, finish = 0.44 },
			windup = {
				root = CFrame.new(0.06, -0.03, 0.05) * CFrame.Angles(0, math.rad(26), math.rad(5)),
				rightShoulder = CFrame.Angles(math.rad(20), math.rad(8), math.rad(18)),
				rightElbow = CFrame.Angles(math.rad(62), 0, math.rad(-8)),
				leftShoulder = CFrame.Angles(math.rad(8), math.rad(-26), math.rad(-48)),
				leftElbow = CFrame.Angles(math.rad(92), 0, math.rad(15)),
				leftWrist = CFrame.Angles(0, math.rad(-8), math.rad(-10)),
				waist = CFrame.Angles(0, math.rad(28), math.rad(5)),
				neck = CFrame.Angles(0, math.rad(-13), 0),
			},
			strike = {
				root = CFrame.new(-0.09, -0.02, -0.18) * CFrame.Angles(math.rad(-6), math.rad(-38), math.rad(-7)),
				rightShoulder = CFrame.Angles(math.rad(20), math.rad(-5), math.rad(18)),
				rightElbow = CFrame.Angles(math.rad(58), 0, math.rad(-8)),
				leftShoulder = CFrame.Angles(math.rad(72), math.rad(28), math.rad(48)),
				leftElbow = CFrame.Angles(math.rad(7), 0, math.rad(5)),
				leftWrist = CFrame.Angles(math.rad(-6), math.rad(9), math.rad(8)),
				waist = CFrame.new(0, 0, -0.16) * CFrame.Angles(math.rad(-7), math.rad(-40), math.rad(-7)),
				neck = CFrame.Angles(0, math.rad(17), 0),
			},
		},
		[3] = {
			timings = { windup = 0.16, strike = 0.29, finish = 0.62 },
			impactHold = 0.055,
			windup = {
				root = CFrame.new(0, -0.1, 0.08) * CFrame.Angles(math.rad(8), 0, 0),
				rightShoulder = CFrame.Angles(math.rad(42), math.rad(8), math.rad(28)),
				rightElbow = CFrame.Angles(math.rad(88), 0, math.rad(-15)),
				leftShoulder = CFrame.Angles(math.rad(42), math.rad(-8), math.rad(-28)),
				leftElbow = CFrame.Angles(math.rad(88), 0, math.rad(15)),
				waist = CFrame.Angles(math.rad(9), 0, 0),
				neck = CFrame.Angles(math.rad(-7), 0, 0),
				rightHip = CFrame.Angles(math.rad(-11), 0, math.rad(4)),
				leftHip = CFrame.Angles(math.rad(-11), 0, math.rad(-4)),
				rightKnee = CFrame.Angles(math.rad(17), 0, 0),
				leftKnee = CFrame.Angles(math.rad(17), 0, 0),
			},
			strike = {
				root = CFrame.new(0, -0.04, -0.28) * CFrame.Angles(math.rad(-13), 0, 0),
				rightShoulder = CFrame.Angles(math.rad(74), math.rad(-11), math.rad(-32)),
				rightElbow = CFrame.Angles(math.rad(8), 0, math.rad(-5)),
				leftShoulder = CFrame.Angles(math.rad(74), math.rad(11), math.rad(32)),
				leftElbow = CFrame.Angles(math.rad(7), 0, math.rad(5)),
				waist = CFrame.new(0, 0, -0.24) * CFrame.Angles(math.rad(-14), 0, 0),
				neck = CFrame.Angles(math.rad(8), 0, 0),
				rightHip = CFrame.Angles(math.rad(13), 0, math.rad(3)),
				leftHip = CFrame.Angles(math.rad(13), 0, math.rad(-3)),
				rightKnee = CFrame.Angles(math.rad(-5), 0, 0),
				leftKnee = CFrame.Angles(math.rad(-5), 0, 0),
			},
		},
	},
	Bow = {
		[2] = {
			timings = { windup = 0.12, strike = 0.24, finish = 0.48 },
			windup = {
				root = CFrame.new(-0.02, 0, 0.02) * CFrame.Angles(0, math.rad(10), 0),
				rightShoulder = CFrame.Angles(math.rad(-24), math.rad(-24), math.rad(-82)),
				rightElbow = CFrame.Angles(math.rad(-102), 0, math.rad(-2)),
				rightWrist = CFrame.Angles(0, math.rad(7), math.rad(4)),
				leftShoulder = CFrame.Angles(math.rad(78), math.rad(7), math.rad(7)),
				leftElbow = CFrame.Angles(math.rad(-8), 0, 0),
				leftWrist = CFrame.Angles(0, math.rad(-6), math.rad(-3)),
				waist = CFrame.Angles(0, math.rad(13), math.rad(2)),
				neck = CFrame.Angles(0, math.rad(-7), 0),
			},
			strike = {
				root = CFrame.new(0, 0, -0.035) * CFrame.Angles(math.rad(-2), math.rad(-5), 0),
				rightShoulder = CFrame.Angles(math.rad(-12), math.rad(-8), math.rad(-60)),
				rightElbow = CFrame.Angles(math.rad(-48), 0, math.rad(-3)),
				rightWrist = CFrame.Angles(0, math.rad(-5), math.rad(-3)),
				leftShoulder = CFrame.Angles(math.rad(76), math.rad(7), math.rad(7)),
				leftElbow = CFrame.Angles(math.rad(-5), 0, 0),
				leftWrist = CFrame.Angles(0, math.rad(5), math.rad(3)),
				waist = CFrame.Angles(math.rad(-2), math.rad(-7), math.rad(-1)),
				neck = CFrame.Angles(0, math.rad(4), 0),
			},
		},
		[3] = {
			timings = { windup = 0.24, strike = 0.4, finish = 0.72 },
			impactHold = 0.05,
			windup = {
				root = CFrame.new(0, -0.03, 0.05) * CFrame.Angles(math.rad(2), math.rad(15), math.rad(2)),
				rightShoulder = CFrame.Angles(math.rad(-30), math.rad(-30), math.rad(-90)),
				rightElbow = CFrame.Angles(math.rad(-120), 0, 0),
				rightWrist = CFrame.Angles(0, math.rad(8), math.rad(5)),
				leftShoulder = CFrame.Angles(math.rad(85), math.rad(8), math.rad(8)),
				leftElbow = CFrame.Angles(math.rad(-6), 0, 0),
				leftWrist = CFrame.Angles(0, math.rad(-8), math.rad(-5)),
				waist = CFrame.Angles(math.rad(2), math.rad(20), math.rad(3)),
				neck = CFrame.Angles(math.rad(-2), math.rad(-12), 0),
				rightHip = CFrame.Angles(math.rad(-4), 0, math.rad(2)),
				leftHip = CFrame.Angles(math.rad(4), 0, math.rad(-2)),
			},
			strike = {
				root = CFrame.new(0, 0, -0.05) * CFrame.Angles(math.rad(-3), math.rad(-7), math.rad(-1)),
				rightShoulder = CFrame.Angles(math.rad(-15), math.rad(-10), math.rad(-65)),
				rightElbow = CFrame.Angles(math.rad(-55), 0, math.rad(-3)),
				rightWrist = CFrame.Angles(0, math.rad(-8), math.rad(-4)),
				leftShoulder = CFrame.Angles(math.rad(83), math.rad(8), math.rad(8)),
				leftElbow = CFrame.Angles(math.rad(-4), 0, 0),
				leftWrist = CFrame.Angles(0, math.rad(8), math.rad(4)),
				waist = CFrame.Angles(math.rad(-3), math.rad(-10), math.rad(-2)),
				neck = CFrame.Angles(math.rad(2), math.rad(5), 0),
			},
		},
	},
}

local character
local humanoid
local rootPart
local rigReady = false
local joints = {}
local basePose = {}
local smoothedStance = {}
local walkPhase = 0
local moveBlend = 0
local runBlend = 0
local locomotionState = "Idle"
local attackStartedAt = -math.huge
local lastAttackAt = -math.huge
local activeAttackProfile = Profiles.BareHands
local activeAttackMotion = Profiles.BareHands
local activeComboStage = 1
local activeAttackEntryPoses = {}
local activeAttackEntryWeights = {}
local bareTrailPlayed = false
local combatReadyUntil = -math.huge
local trackedWeaponGrip
local trackedWeaponGripBaseC0
local voidGripFlipped = false
local trackedAnimateScript
local animateScriptWasEnabled = false
local riftwingAnimationOverrideActive = false
local riftwingIdleTrack
local riftwingMoveTrack
local riftwingAnimationInstances = {}
local trackedRunningSound
local runningSoundVolume
local runningSoundMuted = false
local riftwingBlend = 0
local riftwingGlideBlend = 0
local smoothedRiftwingMove = Vector3.zero
local bowIKRig = nil
local bowIKWeight = 0

local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end

local function voidAwakeningOffset(name, elapsed)
	local overwhelmed = VoidAwakeningPose.overwhelmed[name] or IDENTITY
	local awakened = VoidAwakeningPose.awakened[name] or IDENTITY
	local recoilAlpha = smooth(elapsed / VOID_RECOIL_TIME)
	local releaseAlpha = smooth((elapsed - VOID_RELEASE_START) / VOID_RELEASE_TIME)
	local pose = IDENTITY:Lerp(overwhelmed, recoilAlpha):Lerp(awakened, releaseAlpha)

	-- A tight tremor sells the initial overload; it resolves into a slow,
	-- controlled lift once the character has accepted the Needle's power.
	local overload = recoilAlpha * (1 - releaseAlpha)
	if name == "root" then
		local tremor = math.sin(elapsed * 25) * overload
		local hover = math.sin(elapsed * 2.1) * (0.015 + releaseAlpha * 0.025)
		pose *= CFrame.new(tremor * 0.008, hover, 0)
			* CFrame.Angles(0, 0, math.rad(tremor * 0.75))
	elseif name == "rightShoulder" or name == "leftShoulder" then
		pose *= CFrame.Angles(math.rad(math.sin(elapsed * 29) * 0.65 * overload), 0, 0)
	elseif name == "neck" then
		pose *= CFrame.Angles(0, math.rad(math.sin(elapsed * 23) * 0.5 * overload), 0)
	end

	return pose
end

local function setLocomotionState(nextState)
	if locomotionState == nextState then return end
	locomotionState = nextState
	if character and character.Parent then
		character:SetAttribute("LocomotionState", nextState)
	end
end

local function isAnimationJoint(instance)
	return instance:IsA("Motor6D") or instance:IsA("AnimationConstraint")
end

local function jointLabel(joint)
	if joint:IsA("Motor6D") then
		return joint.Part1 and joint.Part1.Name or ""
	end
	return joint.Parent and joint.Parent.Name or ""
end

local function findR15Joint(rig, spec)
	for _, wanted in ipairs(spec.names) do
		local namedJoint = rig:FindFirstChild(wanted, true)
		if namedJoint and isAnimationJoint(namedJoint) then
			return namedJoint
		end
	end

	-- Upgraded avatar joints may be AnimationConstraints whose useful label is
	-- the driven body part rather than the legacy Motor6D name.
	for _, descendant in ipairs(rig:GetDescendants()) do
		if isAnimationJoint(descendant) and jointLabel(descendant) == spec.drivenPart then
			return descendant
		end
	end
end

local function missingR15Parts(rig)
	local missing = {}
	for _, partName in ipairs(R15_REQUIRED_PARTS) do
		if not rig:FindFirstChild(partName) then
			table.insert(missing, partName)
		end
	end
	return missing
end

local function setJointPose(joint, animatedPose, offset, animationSuppression)
	-- Animator has already written Transform by RenderStepped. Damp that pose, then layer combat on top.
	local foundation = animatedPose:Lerp(IDENTITY, math.clamp(animationSuppression or 0, 0, 1))
	joint.Transform = foundation * offset
end

local function remember(name, joint)
	joints[name] = joint
	smoothedStance[name] = IDENTITY
	if joint then
		basePose[joint] = true
	end
end

local function restoreRunningSound()
	if trackedRunningSound and trackedRunningSound.Parent and runningSoundVolume ~= nil then
		trackedRunningSound.Volume = runningSoundVolume
	end
	trackedRunningSound = nil
	runningSoundVolume = nil
	runningSoundMuted = false
end

local function stopRiftwingTracks(fadeTime)
	fadeTime = fadeTime or 0
	local tracksToDestroy = { riftwingIdleTrack, riftwingMoveTrack }
	local animationsToDestroy = table.clone(riftwingAnimationInstances)
	riftwingIdleTrack = nil
	riftwingMoveTrack = nil
	table.clear(riftwingAnimationInstances)

	for _, track in ipairs(tracksToDestroy) do
		if track then
			track:Stop(fadeTime)
		end
	end
	task.delay(fadeTime, function()
		for _, track in ipairs(tracksToDestroy) do
			if track then track:Destroy() end
		end
		for _, animation in ipairs(animationsToDestroy) do
			animation:Destroy()
		end
	end)
end

local function loadRiftwingTrack(animator, animationId, trackName, initialWeight)
	local animation = Instance.new("Animation")
	animation.Name = trackName .. "Animation"
	animation.AnimationId = animationId
	animation.Parent = character
	table.insert(riftwingAnimationInstances, animation)

	local ok, track = pcall(animator.LoadAnimation, animator, animation)
	if not ok then
		warn("Could not load " .. trackName .. ": " .. tostring(track))
		return nil
	end
	track.Name = trackName
	track.Priority = Enum.AnimationPriority.Movement
	track.Looped = true
	track:Play(RIFTWING_TRACK_FADE, initialWeight, 1)
	return track
end

local function restoreCharacterAnimator()
	stopRiftwingTracks(RIFTWING_TRACK_FADE)
	if trackedAnimateScript and trackedAnimateScript.Parent then
		trackedAnimateScript.Enabled = animateScriptWasEnabled
	end
	trackedAnimateScript = nil
	animateScriptWasEnabled = false
	riftwingAnimationOverrideActive = false
end

local function setRiftwingAnimationOverride(active)
	local animateScript = character and character:FindFirstChild("Animate")
	if active then
		if animateScript ~= trackedAnimateScript then
			restoreCharacterAnimator()
			if animateScript and animateScript:IsA("LocalScript") then
				trackedAnimateScript = animateScript
				animateScriptWasEnabled = animateScript.Enabled
			end
		end
		if not riftwingAnimationOverrideActive then
			riftwingAnimationOverrideActive = true
			if trackedAnimateScript then
				trackedAnimateScript.Enabled = false
			end
			local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
			if animator then
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					track:Stop(RIFTWING_TRACK_FADE)
				end
				riftwingIdleTrack = loadRiftwingTrack(
					animator,
					RIFTWING_IDLE_ANIMATION_ID,
					"RiftwingHover",
					1
				)
				riftwingMoveTrack = loadRiftwingTrack(
					animator,
					RIFTWING_MOVE_ANIMATION_ID,
					"RiftwingGlide",
					RIFTWING_TRACK_EPSILON
				)
			end
		end
	elseif riftwingAnimationOverrideActive or trackedAnimateScript then
		restoreCharacterAnimator()
	end
end

local function updateRiftwingTracks(glideBlend, horizontalSpeed)
	if not riftwingAnimationOverrideActive then return end
	local moveWeight = math.clamp(glideBlend, 0, 1)
	local idleWeight = 1 - moveWeight
	if riftwingIdleTrack then
		riftwingIdleTrack:AdjustWeight(math.max(RIFTWING_TRACK_EPSILON, idleWeight), 0)
	end
	if riftwingMoveTrack then
		riftwingMoveTrack:AdjustWeight(math.max(RIFTWING_TRACK_EPSILON, moveWeight), 0)
		riftwingMoveTrack:AdjustSpeed(math.clamp(horizontalSpeed / FULL_RUN_SPEED, 0.68, 1.12))
	end
end

local function restoreRig()
	rigReady = false
	if bowIKRig then
		for _, control in ipairs(bowIKRig.controls or {}) do
			if control.Parent then control:Destroy() end
		end
		if bowIKRig.folder and bowIKRig.folder.Parent then bowIKRig.folder:Destroy() end
		bowIKRig = nil
	end
	bowIKWeight = 0
	restoreCharacterAnimator()
	restoreRunningSound()
	if trackedWeaponGrip and trackedWeaponGrip.Parent then
		trackedWeaponGrip.Transform = IDENTITY
		if trackedWeaponGripBaseC0 then
			trackedWeaponGrip.C0 = trackedWeaponGripBaseC0
		end
	end
	trackedWeaponGrip = nil
	trackedWeaponGripBaseC0 = nil
	voidGripFlipped = false
	for joint in pairs(basePose) do
		if joint.Parent then
			joint.Transform = IDENTITY
		end
	end
	table.clear(joints)
	table.clear(basePose)
	table.clear(smoothedStance)
end

local function currentProfile()
	local item = ItemDatabase.GetById(player:GetAttribute("EquippedWeaponId"))
	return item and Profiles[item.animationProfile or item.weaponClass] or Profiles.BareHands
end

local function currentWeaponGrip()
	local container = character and character:FindFirstChild("EquippedItemVisuals")
	local model = container and container:FindFirstChild("WeaponVisual")
	local primaryPart = model and model.PrimaryPart
	local grip = primaryPart and (primaryPart:FindFirstChild("RightGrip")
		or primaryPart:FindFirstChild("LeftGrip")
		or primaryPart:FindFirstChild("WeaponGrip"))
	if not (grip and grip:IsA("Motor6D")) then
		grip = nil
	end

	if trackedWeaponGrip ~= grip then
		if trackedWeaponGrip and trackedWeaponGrip.Parent then
			trackedWeaponGrip.Transform = IDENTITY
			if trackedWeaponGripBaseC0 then
				trackedWeaponGrip.C0 = trackedWeaponGripBaseC0
			end
		end
		trackedWeaponGrip = grip
		trackedWeaponGripBaseC0 = grip and grip.C0 or nil
		voidGripFlipped = false
	end
	return trackedWeaponGrip
end

local function createBowIKRig()
	if bowIKRig or not character or not humanoid then return bowIKRig end
	local leftUpperArm = character:FindFirstChild("LeftUpperArm")
	local leftHand = character:FindFirstChild("LeftHand")
	local rightUpperArm = character:FindFirstChild("RightUpperArm")
	local rightHand = character:FindFirstChild("RightHand")
	if not (leftUpperArm and leftHand and rightUpperArm and rightHand) then return nil end

	local folder = Instance.new("Folder")
	folder.Name = "LocalBowIK"
	folder.Parent = workspace
	local function targetPart(name)
		local target = Instance.new("Part")
		target.Name = name
		target.Size = Vector3.new(0.1, 0.1, 0.1)
		target.Anchored = true
		target.CanCollide = false
		target.CanTouch = false
		target.CanQuery = false
		target.Transparency = 1
		target.Parent = folder
		return target
	end

	local leftTarget = targetPart("LeftBowHand")
	local rightTarget = targetPart("RightDrawHand")
	local leftPole = targetPart("LeftElbowPole")
	local rightPole = targetPart("RightElbowPole")
	local function control(name, chainRoot, endEffector, target, pole)
		local ik = Instance.new("IKControl")
		ik.Name = name
		ik.Type = Enum.IKControlType.Transform
		ik.ChainRoot = chainRoot
		ik.EndEffector = endEffector
		ik.Target = target
		ik.Pole = pole
		ik.Priority = 100
		ik.SmoothTime = 0.08
		ik.Weight = 0
		ik.Parent = humanoid
		return ik
	end

	bowIKRig = {
		folder = folder,
		leftTarget = leftTarget,
		rightTarget = rightTarget,
		leftPole = leftPole,
		rightPole = rightPole,
		controls = {
			control("LeftBowArmIK", leftUpperArm, leftHand, leftTarget, leftPole),
			control("RightDrawArmIK", rightUpperArm, rightHand, rightTarget, rightPole),
		},
	}
	return bowIKRig
end

local function updateBowIK(deltaTime, active)
	local rig = createBowIKRig()
	if not rig or not rootPart then return end
	local alpha = 1 - math.exp(-BOW_IK_RESPONSE * deltaTime)
	bowIKWeight += (((active and 1 or 0) - bowIKWeight) * alpha)
	rig.leftTarget.CFrame = rootPart.CFrame * CFrame.new(-1.85, 1.2, -1.2)
	rig.rightTarget.CFrame = rootPart.CFrame * CFrame.new(0.28, 1.42, -0.55)
	rig.leftPole.CFrame = rootPart.CFrame * CFrame.new(-1.9, 0.25, -0.15)
	rig.rightPole.CFrame = rootPart.CFrame * CFrame.new(1.75, 1.05, 0.2)
	for _, control in ipairs(rig.controls) do
		control.Weight = bowIKWeight
	end
end

local function bindCharacter(newCharacter)
	restoreRig()
	character = newCharacter
	humanoid = newCharacter:WaitForChild("Humanoid", 8)
	rootPart = newCharacter:WaitForChild("HumanoidRootPart", 8)
	if not humanoid or not rootPart then return end
	task.wait(0.15)

	local missingParts = missingR15Parts(newCharacter)
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 or #missingParts > 0 then
		newCharacter:SetAttribute("IWCombatRig", "Unsupported")
		warn(string.format(
			"[CombatAnimation] %s is not a complete R15 avatar. Set Avatar Settings > Avatar Type to R15. Missing: %s",
			newCharacter.Name,
			#missingParts > 0 and table.concat(missingParts, ", ") or "R15 rig type"
		))
		return
	end

	local missingJoints = {}
	for _, spec in ipairs(R15_JOINT_SPECS) do
		local joint = findR15Joint(newCharacter, spec)
		remember(spec.key, joint)
		if not joint then
			table.insert(missingJoints, spec.names[1])
		end
	end
	if #missingJoints > 0 then
		newCharacter:SetAttribute("IWCombatRig", "IncompleteR15")
		warn(string.format(
			"[CombatAnimation] %s has an incomplete R15 joint hierarchy. Missing: %s",
			newCharacter.Name,
			table.concat(missingJoints, ", ")
		))
		return
	end

	rigReady = true
	newCharacter:SetAttribute("IWCombatRig", "R15")

	walkPhase = 0
	moveBlend = 0
	runBlend = 0
	locomotionState = "Idle"
	newCharacter:SetAttribute("LocomotionState", locomotionState)
	attackStartedAt = -math.huge
	activeAttackProfile = currentProfile()
	activeAttackMotion = activeAttackProfile
	activeComboStage = 1
	activeAttackEntryPoses = {}
	activeAttackEntryWeights = {}
	bareTrailPlayed = false
	combatReadyUntil = -math.huge
	riftwingBlend = 0
	riftwingGlideBlend = 0
	smoothedRiftwingMove = Vector3.zero
end

local function makeBareAttackTrail(comboStage)
	if player:GetAttribute("IWSettingCombatVfxEnabled") == false then return end
	if not rootPart or not rootPart.Parent then return end
	local folder = Instance.new("Folder")
	folder.Name = "BareHandMotionTrail"
	folder.Parent = workspace
	Debris:AddItem(folder, 0.38)

	local trailCount = comboStage == 3 and 3 or 2
	for index = 1, trailCount do
		local slash = Instance.new("Part")
		slash.Name = "MotionArc" .. index
		slash.Anchored = true
		slash.CanCollide = false
		slash.CanTouch = false
		slash.CanQuery = false
		slash.CastShadow = false
		slash.Material = Enum.Material.Neon
		slash.Color = index == 1 and Color3.fromRGB(231, 181, 91)
			or (index == 2 and Color3.fromRGB(126, 203, 184) or Color3.fromRGB(182, 55, 43))
		slash.Transparency = 0.35
		slash.Size = Vector3.new(0.04, 0.08, 2.5 + index * 0.4)
		local direction = comboStage == 2 and -1 or 1
		slash.CFrame = rootPart.CFrame * CFrame.new(0.45 - index * 0.35, 0.4 + index * 0.28, -2.1)
			* CFrame.Angles(math.rad(-8), math.rad(-28 * direction), math.rad((38 + index * 18) * direction))
		slash.Parent = folder
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = slash
		TweenService:Create(slash, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			CFrame = slash.CFrame * CFrame.new(0, 0, -1.1) * CFrame.Angles(0, 0, math.rad(18)),
			Size = Vector3.new(0.02, 0.03, 4.4),
			Transparency = 1,
		}):Play()
	end
end

local function attackMotion(profile, comboStage)
	local variants = ComboVariants[profile.profileName]
	return variants and variants[comboStage] or profile
end

local function easeOutCubic(value)
	value = math.clamp(value, 0, 1)
	return 1 - (1 - value) ^ 3
end

local function easeInOutCubic(value)
	value = math.clamp(value, 0, 1)
	if value < 0.5 then
		return 4 * value ^ 3
	end
	return 1 - ((-2 * value + 2) ^ 3) / 2
end

local function easeInOutSine(value)
	value = math.clamp(value, 0, 1)
	return -(math.cos(math.pi * value) - 1) / 2
end

local function bodyAttackKeyframe(profileName, comboStage, name, phase)
	local side = comboStage == 2 and -1 or 1
	local finisher = comboStage == 3
	local tuning = AnimationTuning[profileName] or AnimationTuning.BareHands
	local weight = tuning.bodyWeight or 1
	local reach = (tuning.rootReach or 0.08) * (finisher and 1.2 or 1)

	if name == "root" then
		if phase == "windup" then
			return CFrame.new(-0.025 * side * weight, 0, 0.02)
				* CFrame.Angles(0, math.rad(-5 * side), math.rad(-1.2 * side))
		end
		return CFrame.new(0.035 * side * weight, 0, -reach * weight)
			* CFrame.Angles(math.rad(-1.5), math.rad(7 * side), math.rad(1.5 * side))
	end
	return nil
end

local function attackFollowThroughOffset(profileName, comboStage, name)
	local side = comboStage == 2 and -1 or 1
	local tuning = AnimationTuning[profileName] or AnimationTuning.BareHands
	local strength = tuning.followStrength or 0.9
	if comboStage == 3 then
		strength *= 1.12
	end

	if name == "root" then
		return CFrame.new(0.025 * side * strength, 0, -0.045 * strength)
			* CFrame.Angles(math.rad(-1.5 * strength), math.rad(8 * side * strength), math.rad(2 * side * strength))
	elseif name == "rightShoulder" then
		return CFrame.Angles(math.rad(7 * strength), math.rad(-12 * side * strength), math.rad(-18 * side * strength))
	elseif name == "rightElbow" then
		return CFrame.Angles(math.rad(6 * strength), 0, math.rad(-4 * side * strength))
	elseif name == "rightWrist" then
		return CFrame.Angles(0, math.rad(-6 * side * strength), math.rad(-8 * side * strength))
	elseif name == "leftShoulder" then
		return CFrame.Angles(math.rad(2 * strength), math.rad(5 * side * strength), math.rad(7 * side * strength))
	elseif name == "waist" then
		return CFrame.new(0, 0, -0.035 * strength)
			* CFrame.Angles(math.rad(-2 * strength), math.rad(10 * side * strength), math.rad(2.5 * side * strength))
	elseif name == "neck" then
		return CFrame.Angles(0, math.rad(-4 * side * strength), 0)
	end
	return IDENTITY
end

local function attackOffset(profile, profileName, comboStage, name, elapsed, entryPose, entryWeight)
	local timings = profile.timings
	local tuning = AnimationTuning[profileName] or AnimationTuning.BareHands
	if elapsed < 0 or elapsed >= timings.finish then
		return IDENTITY, 0
	end
	local windup = profile.windup[name]
		or bodyAttackKeyframe(profileName, comboStage, name, "windup")
		or IDENTITY
	local strike = profile.strike[name]
		or bodyAttackKeyframe(profileName, comboStage, name, "strike")
		or IDENTITY
	local followThrough = profile.followThrough and profile.followThrough[name]
		or strike * attackFollowThroughOffset(profileName, comboStage, name)
	local impactHold = profile.impactHold or tuning.impactHold or (comboStage == 3 and 0.06 or 0.035)
	if elapsed < timings.windup then
		local alpha = smooth(elapsed / timings.windup)
		local startingPose = entryPose or IDENTITY
		local startingWeight = math.clamp(entryWeight or 0, 0, 1)
		return startingPose:Lerp(windup, alpha), startingWeight + (1 - startingWeight) * alpha
	elseif elapsed < timings.strike then
		-- Katana cuts use a lower-acceleration arc so the hand and blade remain
		-- readable together even when a client drops frames during the strike.
		local strikeProgress = (elapsed - timings.windup) / (timings.strike - timings.windup)
		local alpha = profileName == "Katana"
			and easeInOutSine(strikeProgress)
			or easeInOutCubic(strikeProgress)
		return windup:Lerp(strike, alpha), 1
	elseif elapsed < timings.strike + impactHold then
		return strike, 1
	else
		local followStart = timings.strike + impactHold
		local available = math.max(0.02, timings.finish - followStart)
		local requestedFollow = tuning.followDuration or 0.075
		local followDuration = math.min(requestedFollow + (comboStage == 3 and 0.015 or 0), available * 0.52)
		local followEnd = followStart + followDuration
		if elapsed < followEnd then
			local alpha = smooth((elapsed - followStart) / followDuration)
			return strike:Lerp(followThrough, alpha), 1
		end
		local recoveryDuration = math.max(0.01, timings.finish - followEnd)
		local alpha = smooth((elapsed - followEnd) / recoveryDuration)
		return followThrough:Lerp(IDENTITY, alpha), 1 - alpha
	end
end

local function captureAttackHandoff(now)
	local poses = {}
	local weights = {}
	local elapsed = now - attackStartedAt
	if elapsed < 0 or elapsed >= activeAttackMotion.timings.finish then
		return poses, weights
	end

	for _, spec in ipairs(R15_JOINT_SPECS) do
		local pose, weight = attackOffset(
			activeAttackMotion,
			activeAttackProfile.profileName,
			activeComboStage,
			spec.key,
			elapsed,
			activeAttackEntryPoses[spec.key],
			activeAttackEntryWeights[spec.key]
		)
		if weight > ATTACK_HANDOFF_EPSILON then
			poses[spec.key] = pose
			weights[spec.key] = weight
		end
	end
	return poses, weights
end

local function riftwingSecondaryOffset(name, cycle, glideBlend)
	local pulse = math.sin(cycle)
	local strength = 1 - glideBlend * 0.45
	if name == "rightShoulder" or name == "leftShoulder" then
		return CFrame.Angles(math.rad(-1.3 * pulse * strength), 0, 0)
	elseif name == "waist" then
		return CFrame.Angles(0, math.rad(1.1 * pulse * strength), 0)
	elseif name == "rightHip" or name == "leftHip" then
		return CFrame.Angles(math.rad(1.5 * pulse * strength), 0, 0)
	elseif name == "rightKnee" or name == "leftKnee" then
		return CFrame.Angles(math.rad(-1.1 * pulse * strength), 0, 0)
	end
	return IDENTITY
end

local function riftwingAttackOffset(comboStage, name, elapsed, timings)
	local motion = RiftwingAttackPose[comboStage]
	if not motion then return IDENTITY end
	local windup = motion.windup[name]
	local strike = motion.strike[name]
	if not windup and not strike then return IDENTITY end
	windup = windup or IDENTITY
	strike = strike or IDENTITY

	if elapsed < 0 or elapsed >= timings.finish then
		return IDENTITY
	elseif elapsed < timings.windup then
		return IDENTITY:Lerp(windup, smooth(elapsed / timings.windup))
	elseif elapsed < timings.strike then
		local alpha = easeOutCubic((elapsed - timings.windup) / (timings.strike - timings.windup))
		return windup:Lerp(strike, alpha)
	end

	local impactHold = comboStage == 3 and 0.06 or 0.035
	if elapsed < timings.strike + impactHold then
		return strike
	end
	local recoveryDuration = math.max(0.01, timings.finish - timings.strike - impactHold)
	local alpha = smooth((elapsed - timings.strike - impactHold) / recoveryDuration)
	return strike:Lerp(IDENTITY, alpha)
end

local function beginAttack(comboStage, chargeAlpha)
	if not humanoid or humanoid.Health <= 0 then return end
	local now = os.clock()
	local _, normalizedStage = CombatConfig.GetStage(comboStage)
	if now - lastAttackAt < 0.16 and normalizedStage == activeComboStage then return end
	local entryPoses, entryWeights = captureAttackHandoff(now)
	lastAttackAt = now
	activeAttackProfile = currentProfile()
	activeComboStage = normalizedStage
	activeAttackMotion = attackMotion(activeAttackProfile, activeComboStage)
	activeAttackEntryPoses = entryPoses
	activeAttackEntryWeights = entryWeights
	attackStartedAt = now
	if activeAttackProfile.profileName == "Bow" then
		attackStartedAt -= activeAttackMotion.timings.windup * math.clamp(tonumber(chargeAlpha) or 0, 0, 1)
	end
	bareTrailPlayed = false
	combatReadyUntil = now + 2.6
	if character and character.Parent then
		character:SetAttribute("CombatComboStage", activeComboStage)
	end
end

-- Animator writes joint transforms before PreSimulation. Layer combat here so the
-- newer AnimationConstraint avatar rigs cannot overwrite equipped weapon swings.
RunService.PreSimulation:Connect(function(deltaTime)
	if not character or not character.Parent or not humanoid or humanoid.Health <= 0 then return end
	if not rootPart or not rootPart.Parent then return end
	if not rigReady then return end

	local profile = currentProfile()
	local equipped = profile ~= Profiles.BareHands
	local voidAwakeningActive = player:GetAttribute("IWTutorialCutsceneActive") == true
		and player:GetAttribute("IWTutorialCutsceneItemId") == VOID_AWAKENING_ITEM_ID
	local bowCharging = equipped and profile.profileName == "Bow" and player:GetAttribute("LocalBowCharging") == true
	local bowChargeAlpha = bowCharging and math.clamp(tonumber(player:GetAttribute("LocalBowChargeAlpha")) or 0, 0, 1) or 0
	if profile.profileName == "Bow" or bowIKRig then
		updateBowIK(deltaTime, bowCharging)
	end
	local riftwingEquipped = player:GetAttribute("EquippedRelicId") == RIFTWING_RELIC_ID
		and not voidAwakeningActive
	setRiftwingAnimationOverride(riftwingEquipped)
	local runningSound = rootPart:FindFirstChild("Running")
	if runningSound ~= trackedRunningSound then
		restoreRunningSound()
		if runningSound and runningSound:IsA("Sound") then
			trackedRunningSound = runningSound
			runningSoundVolume = runningSound.Volume
		end
	end
	if trackedRunningSound then
		if riftwingEquipped then
			if not runningSoundMuted then
				runningSoundVolume = trackedRunningSound.Volume
				runningSoundMuted = true
			end
			trackedRunningSound.Volume = 0
		elseif runningSoundMuted then
			trackedRunningSound.Volume = runningSoundVolume or 0.65
			runningSoundMuted = false
		end
	end
	local horizontalVelocity = Vector3.new(rootPart.AssemblyLinearVelocity.X, 0, rootPart.AssemblyLinearVelocity.Z)
	local horizontalSpeed = horizontalVelocity.Magnitude
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
	local hasHorizontalMotion = humanoid.MoveDirection.Magnitude > 0.08 and horizontalSpeed > 0.45
	local moving = hasHorizontalMotion and (grounded or riftwingEquipped)
	local targetMoveBlend = moving and 1 or 0
	local targetRunBlend = moving and smooth((horizontalSpeed - RUN_BLEND_START_SPEED) / (FULL_RUN_SPEED - RUN_BLEND_START_SPEED)) or 0
	local locomotionAlpha = 1 - math.exp(-LOCOMOTION_RESPONSE * deltaTime)
	moveBlend += (targetMoveBlend - moveBlend) * locomotionAlpha
	runBlend += (targetRunBlend - runBlend) * locomotionAlpha

	local phaseRate = 7 + (10.2 - 7) * runBlend
	local expectedSpeed = 8 + 8 * runBlend
	if moving then
		phaseRate *= math.clamp(horizontalSpeed / expectedSpeed, 0.72, 1.35)
		walkPhase += deltaTime * phaseRate
	else
		walkPhase += deltaTime * 2
	end

	local now = os.clock()
	local voidPoseStartedAt = tonumber(player:GetAttribute("IWTutorialCutscenePoseStartedAt")) or now
	local voidAwakeningElapsed = math.max(0, now - voidPoseStartedAt)
	local breathe = math.sin(now * 1.7)
	local attackElapsed = now - attackStartedAt
	local timings = activeAttackMotion.timings
	local riftwingAlpha = 1 - math.exp(-RIFTWING_RESPONSE * deltaTime)
	riftwingBlend += ((riftwingEquipped and 1 or 0) - riftwingBlend) * riftwingAlpha
	local localMove = rootPart.CFrame:VectorToObjectSpace(humanoid.MoveDirection)
	local riftwingGlideAlpha = 1 - math.exp(-RIFTWING_GLIDE_RESPONSE * deltaTime)
	riftwingGlideBlend += (((moving and riftwingEquipped) and 1 or 0) - riftwingGlideBlend) * riftwingGlideAlpha
	smoothedRiftwingMove = smoothedRiftwingMove:Lerp(localMove, riftwingGlideAlpha)
	local riftwingCycle = now * 1.35
	local glideBlend = smooth(riftwingGlideBlend) * riftwingBlend
	local hoverBob = RIFTWING_BOB_HEIGHT * (1 - glideBlend * 0.68)
	local riftwingHeight = (RIFTWING_HEIGHT + glideBlend * 0.08 + math.sin(riftwingCycle) * hoverBob) * riftwingBlend
	updateRiftwingTracks(glideBlend, horizontalSpeed)

	if riftwingEquipped or riftwingBlend > 0.5 then
		setLocomotionState(moving and "RiftwingGlide" or "RiftwingHover")
	elseif not grounded then
		setLocomotionState("Airborne")
	elseif moving then
		setLocomotionState(runBlend >= 0.5 and "Run" or "Walk")
	else
		setLocomotionState("Idle")
	end

	if activeAttackProfile == Profiles.BareHands
		and attackElapsed >= timings.windup
		and not bareTrailPlayed
		and attackElapsed < timings.finish
	then
		bareTrailPlayed = true
		makeBareAttackTrail(activeComboStage)
	end

	-- Normal equipment keeps Roblox locomotion; Riftwing fades it out into a controlled glide.
	local standardMoveBlend = moveBlend * (1 - riftwingBlend)
	local standardStride = math.sin(walkPhase) * standardMoveBlend
	local standardCounterStride = math.sin(walkPhase + math.pi) * standardMoveBlend
	local weaponSway = equipped and (0.018 + 0.022 * runBlend) or 0
	local forwardLean = equipped and math.rad(1.2 + 2.2 * runBlend) * standardMoveBlend or 0
	local walkOffsets = {
		rightShoulder = CFrame.Angles(standardStride * weaponSway, 0, standardStride * 0.008),
		leftShoulder = CFrame.Angles(standardCounterStride * weaponSway * 1.8, 0, standardCounterStride * 0.01),
		rightElbow = CFrame.Angles(-math.rad(2.5) * standardMoveBlend, 0, standardStride * 0.006),
		leftElbow = CFrame.Angles(-math.rad(4) * standardMoveBlend, 0, standardCounterStride * 0.008),
		rightWrist = CFrame.Angles(0, 0, standardCounterStride * 0.01),
		leftWrist = CFrame.Angles(0, 0, standardStride * 0.01),
		waist = CFrame.Angles(-forwardLean, standardStride * 0.014, standardStride * 0.008),
		neck = CFrame.Angles(forwardLean * 0.35, standardCounterStride * 0.01, -standardStride * 0.006),
	}

	-- Each weapon class keeps a readable carry pose, then relaxes it enough for
	-- Roblox locomotion to remain natural while the player moves.
	local profileTuning = AnimationTuning[profile.profileName] or AnimationTuning.BareHands
	local stanceWeight = 0
	if equipped then
		local idleWeight = profileTuning.stanceWeight or 0.5
		local movingWeight = profileTuning.movingStanceWeight or idleWeight
		stanceWeight = idleWeight + (movingWeight - idleWeight) * standardMoveBlend
		stanceWeight *= 1 - riftwingBlend * 0.25
		if bowCharging then stanceWeight = 1 end
	elseif now < combatReadyUntil then
		stanceWeight = profileTuning.stanceWeight or 1
	end
	local stanceActive = stanceWeight > 0.001
	local stanceAlpha = 1 - math.exp(-STANCE_RESPONSE * deltaTime)
	for name, joint in pairs(joints) do
		if joint and joint.Parent and basePose[joint] then
			local animatedPose = joint.Transform
			local stancePose = profile.stance[name] or IDENTITY
			if bowCharging and (name == "waist" or name == "neck" or name == "root") then
				stancePose = stancePose:Lerp(profile.windup[name] or stancePose, smooth(bowChargeAlpha) * 0.45)
			end
			local targetStance = stanceActive
				and IDENTITY:Lerp(stancePose, stanceWeight)
				or IDENTITY
			if stanceActive and name == "rightWrist" then
				targetStance *= CFrame.Angles(0, 0, breathe * 0.018)
			elseif stanceActive and name == "waist" then
				targetStance *= CFrame.Angles(0, breathe * 0.012, 0)
			end

			local stance = (smoothedStance[name] or IDENTITY):Lerp(targetStance, stanceAlpha)
			smoothedStance[name] = stance

			local walkOffset = walkOffsets[name] or IDENTITY
			if bowCharging then
				walkOffset = walkOffset:Lerp(IDENTITY, 0.86)
			end
			local attackPose, attackWeight = attackOffset(
				activeAttackMotion,
				activeAttackProfile.profileName,
				activeComboStage,
				name,
				attackElapsed,
				activeAttackEntryPoses[name],
				activeAttackEntryWeights[name]
			)
			local isUpperBody = name == "rightShoulder" or name == "leftShoulder"
				or name == "rightElbow" or name == "leftElbow"
				or name == "rightWrist" or name == "leftWrist"
			local isCore = name == "root" or name == "waist" or name == "neck"
			local isLowerBody = name == "rightHip" or name == "leftHip"
				or name == "rightKnee" or name == "leftKnee"
			local isCombatJoint = isUpperBody or isCore or isLowerBody
			local riftwingPoseWeight = riftwingBlend
			if attackWeight > 0 and isCombatJoint then
				riftwingPoseWeight *= 1 - attackWeight * 0.92
			end

			local customOffset = walkOffset * stance
			if attackWeight > 0 and isCombatJoint then
				local attackTuning = AnimationTuning[activeAttackProfile.profileName] or AnimationTuning.BareHands
				local upperStrength = attackTuning.attackStrength or 0.88
				local coreStrength = attackTuning.coreAttackStrength or upperStrength * 0.55
				local lowerStrength = attackTuning.lowerAttackStrength or upperStrength * 0.4
				if activeComboStage == 3 then
					upperStrength = math.min(1, upperStrength + 0.04)
					coreStrength = math.min(0.82, coreStrength + 0.06)
					lowerStrength = math.min(0.68, lowerStrength + 0.05)
				end
				local jointStrength = isCore and coreStrength or (isLowerBody and lowerStrength or upperStrength)
				local groundedAttackPose = IDENTITY:Lerp(attackPose, jointStrength)
				customOffset = walkOffset:Lerp(IDENTITY, math.clamp(attackWeight * 0.85, 0, 1))
					* stance:Lerp(IDENTITY, attackWeight)
					* groundedAttackPose
			end

			local riftwingOffset = IDENTITY
			if name == "root" and riftwingBlend > 0.001 then
				local drift = math.sin(riftwingCycle * 0.55) * math.rad(1.2) * (1 - glideBlend)
				local pitch = math.rad(1.5) * (1 - glideBlend) - math.rad(9) * glideBlend
				local bank = -math.rad(5) * smoothedRiftwingMove.X * glideBlend - drift * 0.7
				riftwingOffset = CFrame.new(0, riftwingHeight, 0)
					* CFrame.Angles(pitch, drift, bank)
			elseif riftwingPoseWeight > 0.001 then
				local secondaryPose = riftwingSecondaryOffset(name, riftwingCycle, glideBlend)
				riftwingOffset = IDENTITY:Lerp(secondaryPose, riftwingPoseWeight)
			end
			local aerialAttackOffset = riftwingAttackOffset(activeComboStage, name, attackElapsed, timings)
			customOffset = riftwingOffset * IDENTITY:Lerp(aerialAttackOffset, riftwingBlend) * customOffset

			local animationSuppression = 0
			if attackWeight > 0 then
				if isUpperBody then
					animationSuppression = 0.82 * attackWeight
				elseif isCore then
					animationSuppression = 0.28 * attackWeight
				elseif isLowerBody then
					animationSuppression = 0.3 * attackWeight
				end
			elseif stanceActive then
				if isUpperBody then
					animationSuppression = (bowCharging and 0.92 or 0.68) * stanceWeight
				elseif isCore then
					animationSuppression = (bowCharging and 0.28 or 0.15) * stanceWeight
				end
			end
			if voidAwakeningActive then
				customOffset = voidAwakeningOffset(name, voidAwakeningElapsed)
				animationSuppression = 1
			end
			if not (bowCharging and isUpperBody and bowIKRig) then
				setJointPose(
					joint,
					animatedPose,
					customOffset,
					animationSuppression
				)
			end
		end
	end

	local grip = currentWeaponGrip()
	if grip then
		if voidAwakeningActive and trackedWeaponGripBaseC0 then
			-- The equip grip points the Needle downward once the arm is raised.
			-- Flip only for the reveal, then restore it behind the closing blink.
			grip.Transform = IDENTITY
			grip.C0 = trackedWeaponGripBaseC0 * CFrame.Angles(math.pi, 0, 0)
			voidGripFlipped = true
		else
			if voidGripFlipped and trackedWeaponGripBaseC0 then
				grip.C0 = trackedWeaponGripBaseC0
				voidGripFlipped = false
			end
			if profile.profileName == "Bow" and grip.Name == "LeftGrip" and grip.Part0 then
				local camera = workspace.CurrentCamera
				local forward = bowCharging and camera and camera.CFrame.LookVector or rootPart.CFrame.LookVector
				if math.abs(forward:Dot(Vector3.yAxis)) > 0.96 then forward = rootPart.CFrame.LookVector end
				local desired = CFrame.lookAt(grip.Part0.Position, grip.Part0.Position + forward, Vector3.yAxis)
				grip.Transform = IDENTITY
				grip.C0 = grip.Part0.CFrame:ToObjectSpace(desired * grip.C1)
			else
				-- A real grip stays locked in the palm; the wrist and arm drive the weapon.
				grip.Transform = IDENTITY
			end
		end
	end
end)

local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")
local attackAnimationSignal = clientSignals:WaitForChild("CombatAttackAnimation")
local attackBroadcast = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("WeaponAttackBroadcast")
attackAnimationSignal.Event:Connect(beginAttack)
attackBroadcast.OnClientEvent:Connect(function(actor, _, comboStage, attackData)
	if actor == player then
		local _, normalizedStage = CombatConfig.GetStage(comboStage)
		if normalizedStage ~= activeComboStage or os.clock() - lastAttackAt > CombatConfig.VisualDuplicateWindow then
			beginAttack(normalizedStage, type(attackData) == "table" and attackData.chargeAlpha or nil)
		end
	end
end)

player.CharacterAdded:Connect(bindCharacter)
player.CharacterRemoving:Connect(function()
	restoreRig()
	character = nil
	humanoid = nil
	rootPart = nil
end)

if player.Character then task.spawn(bindCharacter, player.Character) end
