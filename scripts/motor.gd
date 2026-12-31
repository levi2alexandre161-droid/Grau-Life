extends AudioStreamPlayer

# Loop of exhaust pulses with a short resonant decay. No external samples.
func _ready():
	setup_wind()
	var sample = AudioStreamWAV.new()
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.mix_rate = 22050
	sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sample.loop_end = 4410
	var data = PackedByteArray()
	data.resize(sample.loop_end*2)
	for i in sample.loop_end:
		var t = float(i)/sample.loop_end
		var phase = TAU*12*t
		var pulse = exp(-4*fmod(t*12,1.0))
		var wave = sin(phase)+.62*sin(phase*2)+pulse*(sin(phase*4)+.6*sin(phase*7))
		data.encode_s16(i*2,int(9500*wave*(.84+.16*sin(TAU*t*3))))
	sample.data = data
	stream = sample
	volume_db = -60
	if OS.has_feature("web"): playback_type=AudioServer.PLAYBACK_TYPE_STREAM

func update_motor(game,dt):
	if not playing and game.sound and DisplayServer.get_name()!="headless": play()
	var drive=game.ride
	var frequency=drive.rpm*[.00032,.00019,.000225][game.garage.model]
	pitch_scale=lerpf(pitch_scale,frequency*(.82 if game.career.has(3) else 1.0),1-exp(-dt*24))
	var level=-24+drive.power*10-drive.shift*70 if game.riding() and game.sound else -80
	if drive.cut: level-=20
	volume_db=move_toward(volume_db,level,dt*360)
	wind.volume_db=move_toward(wind.volume_db,-50+game.speed*.62 if game.sound and game.riding() and game.speed>3 else -80,dt*90)
	if playing and not wind.playing: wind.play()

var wind=AudioStreamPlayer.new()
func setup_wind():
	var noise=AudioStreamWAV.new()
	noise.format=AudioStreamWAV.FORMAT_16_BITS
	noise.mix_rate=22050
	noise.loop_mode=AudioStreamWAV.LOOP_FORWARD
	noise.loop_end=44100
	var bytes=PackedByteArray()
	bytes.resize(noise.loop_end*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=192
	var air=0.0
	for i in noise.loop_end:
		air=lerpf(air,rng.randf_range(-1,1),.16)
		bytes.encode_s16(i*2,int(30000*air*minf(1,minf(i,noise.loop_end-1-i)/120)))
	noise.data=bytes
	add_child(wind)
	wind.stream=noise
	wind.volume_db=-80
	if OS.has_feature("web"): wind.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
