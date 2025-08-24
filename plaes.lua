local players = game:GetService("Players")
local plr = players.LocalPlayer
local cd = false
local Settings = {
    Autoparry = { Toggle = true, Range = 9, Delay = 0, Fov = 180, Facing = false, Dodgerange = 3, Aimhelper = true },
    ESP = { Toggle = false, Config = {} },
    Tpaura = { Toggle = false }
}

local anims = {
    ["rbxassetid://10469493270"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://10469630950"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://10469639222"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://10469643643"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13532562418"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13532600125"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13532604085"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13294471966"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13491635433"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13296577783"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13295919399"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13295936866"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13370310513"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13390230973"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13378751717"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13378708199"] = { [1] = 0, [2] = 0.30 },
}

local dodges = {
    ["rbxassetid://10479335397"] = { [1] = 0, [2] = 0.50 }, 
    ["rbxassetid://13380255751"] = { [1] = 0, [2] = 0.50 }
}

local barrages = {
    ["rbxassetid://10466974800"] = { [1] = 0.20, [2] = 1.80 },
    ["rbxassetid://12534735382"] = { [1] = 0.20, [2] = 1.80 }
}

local abilities = {
    ["rbxassetid://10468665991"] = { [1] = 0.15, [2] = 0.60 },
    ["rbxassetid://13376869471"] = { [1] = 0.05, [2] = 1 },
    ["rbxassetid://13376962659"] = { [1] = 0, [2] = 2 },
    ["rbxassetid://12296882427"] = { [1] = 0.05, [2] = 1 },
    ["rbxassetid://13309500827"] = { [1] = 0.05, [2] = 1 },
    ["rbxassetid://13365849295"] = { [1] = 0, [2] = 1 },
    ["rbxassetid://13377153603"] = { [1] = 0, [2] = 1 },
    ["rbxassetid://12509505723"] = { [1] = 0.09, [2] = 2 },
}

local closestplr, anim, dodge, ability, barrage

function closest()
    local list = {}
    for _, v in next, players:GetChildren() do
        if v.Character and plr.Character:FindFirstChild("HumanoidRootPart") and v ~= plr and v.Character:FindFirstChild("HumanoidRootPart") then
            if (v.Character.HumanoidRootPart.Position - plr.Character.HumanoidRootPart.Position).Magnitude < Settings.Autoparry.Range then
                table.insert(list, v)
            end
        end
    end
    return list
end

function isfacing(object)
    if Settings.Autoparry.Facing then
        local plrDirection = plr.Character.Head.CFrame.LookVector
        local unit = (object.Head.Position - plr.Character.Head.Position).Unit
        local value = math.pow((plrDirection - unit).Magnitude / 2, 2)
        return not (value >= Settings.Autoparry.Fov / 360)
    end
    return true
end

function allowed(enemy)
    return not plr.Character:FindFirstChild("M1ing") and isfacing(enemy)
end

local durations = {
    ["anim" ] = 0.3,
    ["dodge" ] = 0.35,
    ["barrage" ] = 0.9,
    ["ability" ] = 0.6,
}

function def(action, enemy)
    if cd then return end
    task.wait(Settings.Autoparry.Delay)
    cd = true
    print("Parry attempt: "..action)

    plr.Character.Communicate:FireServer({["Goal"] = "KeyPress", ["Key"] = Enum.KeyCode.F})

    local conn
    conn = game:GetService("RunService").RenderStepped:Connect(function()
        if enemy and enemy:FindFirstChild("HumanoidRootPart") then
            plr.Character.HumanoidRootPart.CFrame = CFrame.lookAt(
                plr.Character.HumanoidRootPart.Position,
                enemy.HumanoidRootPart.Position
            )
        end
    end)

    task.wait(durations[action])

    plr.Character.Communicate:FireServer({["Goal"] = "KeyRelease",["Key"] = Enum.KeyCode.F})
    if conn then conn:Disconnect() end

    cd = false
end

function parry()
    for _, c in closest() do
        if c and c.Character and c.Character:FindFirstChild("Humanoid") and c.Character.Humanoid:FindFirstChild("Animator") then
            for _, v in next, c.Character.Humanoid.Animator:GetPlayingAnimationTracks() do
                anim = anims[v.Animation.AnimationId] 
                dodge = dodges[v.Animation.AnimationId]
                ability = abilities[v.Animation.AnimationId]
                barrage = barrages[v.Animation.AnimationId]

                if allowed(c.Character) and anim and v.TimePosition >= anim[1] and v.TimePosition <= anim[2] then
                    task.spawn(function() def("anim", c.Character) end)
                elseif allowed(c.Character) and dodge and v.TimePosition > dodge[1] and v.TimePosition < dodge[2] then
                    task.spawn(function() def("dodge", c.Character) end)
                elseif allowed(c.Character) and barrage and v.TimePosition > barrage[1] and v.TimePosition < barrage[2] then
                    task.spawn(function() def("barrage", c.Character) end)
                elseif allowed(c.Character) and ability and v.TimePosition > ability[1] and v.TimePosition < ability[2] then
                    task.spawn(function() def("ability", c.Character) end)
                end
            end
        end
    end
end

task.spawn(function()
    game:GetService("RunService").RenderStepped:Connect(function()
        if Settings.Autoparry.Toggle then
            parry()
        end
    end)
end)

warn("Executed")
