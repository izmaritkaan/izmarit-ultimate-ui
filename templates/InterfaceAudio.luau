-- Client-only. Roblox bundled content, no asset permissions or uploads required.
-- The pitched source is centred on G4. Keep navigation quieter than confirmation.
local TweenService=game:GetService("TweenService")
local InterfaceAudio={}
local assets={
	tone="rbxasset://sounds/volume_slider.ogg",
	tap="rbxasset://sounds/action_jump_land.mp3",
	air="rbxasset://sounds/brawl/sword_whoosh.wav",
}
-- source, pitch in semitones, gain, tail in seconds, delay
local cues={
	focus={{"tone",12,0.062,0.053,0}},
	press={{"tap",8,0.29,0.10,0},{"tone",0,0.088,0.105,0}},
	back={{"tone",2,0.098,0.10,0},{"tone",-5,0.093,0.145,0.052}},
	select={{"tap",5,0.35,0.11,0},{"tone",7,0.12,0.13,0},{"tone",12,0.063,0.15,0.047}},
	enter={{"air",3,0.068,0.27,0},{"tone",0,0.134,0.19,0},{"tone",7,0.104,0.2,0.062},{"tone",12,0.076,0.22,0.119}},
	enable={{"tone",7,0.111,0.11,0},{"tone",12,0.082,0.12,0.043}},
	disable={{"tone",4,0.11,0.11,0},{"tone",0,0.086,0.13,0.045}},
}
function InterfaceAudio.mount(parent)
	local root=Instance.new("Folder")
	root.Name="InterfaceAudio"
	root.Parent=parent
	local output=Instance.new("AudioDeviceOutput")
	output.Parent=root
	local banks,indices,tails={},{},{}
	for kind,asset in assets do
		local bank={}
		banks[kind]=bank
		indices[kind]=0
		for n=1,(if kind=="tone" then 4 else 1) do
			local voice=Instance.new("AudioPlayer")
			voice.Name=kind..n
			voice.Volume=0
			voice.Asset=asset
			voice.Parent=root
			local wire=Instance.new("Wire")
			wire.SourceInstance=voice
			wire.TargetInstance=output
			wire.Parent=voice
			table.insert(bank,voice)
		end
	end
	local api={}
	local gain,version,lastFocus,quietUntil=1,0,-1,0
	function api.volume(value)
		gain=math.clamp(value,0,1)
		version+=1
		for voice,tail in tails do
			tail:Cancel()
			voice:Stop()
			voice.Volume=0
		end
	end
	function api.play(key)
		if gain==0 or not root.Parent or not cues[key] then return end
		local now=os.clock()
		if key=="focus" then
			if now<quietUntil or now-lastFocus<0.105 then return end
			lastFocus=now
		else
			quietUntil=now+0.19
		end
		version+=1
		local ticket=version
		for _,layer in cues[key] do
			local kind,semitones,level,decay,delay=table.unpack(layer)
			local function note()
				if version~=ticket or not root.Parent then return end
				local bank=banks[kind]
				indices[kind]=indices[kind]%#bank+1
				local voice=bank[indices[kind]]
				if not voice.IsReady then return end
				if tails[voice] then tails[voice]:Cancel() end
				voice:Stop()
				voice.TimePosition=0
				voice.PlaybackSpeed=2^(semitones/12)
				voice.Volume=level*gain
				voice:Play()
				local tail=TweenService:Create(voice,TweenInfo.new(decay,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Volume=0})
				tails[voice]=tail
				tail:Play()
			end
			if delay==0 then note() else task.delay(delay,note) end
		end
	end
	function api.destroy()
		version+=1
		root:Destroy()
	end
	return api
end
return InterfaceAudio
