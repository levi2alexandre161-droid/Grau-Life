extends AudioStreamPlayer

# Loop of exhaust pulses with a short resonant decay. No external samples.
func _ready():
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
	var speed = game.speed
	var gear = clampi(int(speed/10),0,4)
	var rpm = .92 + speed*.114 - gear*.63
	var gas = game.throttle
	pitch_scale = lerpf(pitch_scale,(rpm+.34*gas)*(.78 if game.career.has(3) else 1.0),1-exp(-dt*10))
	var level = -23+gas*9 if game.riding() and game.sound else -80
	volume_db = move_toward(volume_db,level,dt*135)
