extends Control
const Model = preload("res://schedule_model.gd")
const FONT = preload("res://assets/GowunDodum-Regular.ttf")
const INK := Color("0c2637")
const DEEP := Color("102f43")
const SEA := Color("164b5c")
const FOAM := Color("62e0ca")
const PAPER := Color("f5ead3")
const CORAL := Color("ff987f")
const MUTED := Color("9cbbbe")
var model = Model.new()
var state := "menu"
var selected := -1
var column := 0
var row := 0
var boxes: Array = []
var scroll_y := 0.0
var scroll_max := 0.0
var pointer_start := Vector2.ZERO
var pointer_drag := false
var message := "배를 고른 다음 빛나는 칸을 눌러 배정하세요."
var best := 0
var unlocked := 1
var checkpoint_score := 0
var checkpoint_trust := 3
var muted := false
var elapsed := 0.0
var sound: AudioStreamPlayer
func _ready() -> void:
 mouse_filter = Control.MOUSE_FILTER_STOP
 _load_save()
 sound = AudioStreamPlayer.new()
 add_child(sound)
 set_process(true)
 queue_redraw()
func _process(delta: float) -> void:
 elapsed += delta
 queue_redraw()
func _load_save() -> void:
 if not FileAccess.file_exists("user://tide_save.json"):
  return
 var parsed = JSON.parse_string(FileAccess.get_file_as_string("user://tide_save.json"))
 if parsed is Dictionary:
  best = maxi(0, int(parsed.get("best", 0)))
  unlocked = clampi(int(parsed.get("unlocked", 1)), 1, 3)
  checkpoint_score = maxi(0, int(parsed.get("score", 0)))
  checkpoint_trust = clampi(int(parsed.get("trust", 3)), 1, 3)
  muted = bool(parsed.get("muted", false))
func _save() -> void:
 var file = FileAccess.open("user://tide_save.json", FileAccess.WRITE)
 if file:
  file.store_string(JSON.stringify({"best":best,"unlocked":unlocked,"score":checkpoint_score,"trust":checkpoint_trust,"muted":muted}))
func start_tutorial() -> void:
 state = "tutorial"
 queue_redraw()
func start_game() -> void:
 model = Model.new()
 state = "planning"
 selected = 0
 column = 0
 row = 0
 scroll_y = 0
 message = "첫 배를 골랐어요. 밝은 칸에 배정해 보세요."
 queue_redraw()
func resume_game() -> void:
 start_game()
 model.load_day(unlocked)
 model.score = checkpoint_score
 model.trust = checkpoint_trust
 message = "%d일차를 이어갑니다. 이전 날의 수익이 보존됐어요." % unlocked
 queue_redraw()
func next_day() -> void:
 if state != "day_result":
  return
 var points: int = model.score
 var hearts: int = model.trust
 model.load_day(model.day + 1)
 model.score = points
 model.trust = hearts
 selected = 0
 column = 0
 row = 0
 scroll_y = 0
 state = "planning"
 message = "새 물때가 시작됩니다. 깊이를 다시 확인하세요."
 queue_redraw()
func restart() -> void:
 start_game()
func next_tick() -> void:
 if state != "planning":
  return
 if not model.advance():
  return
 if model.failed:
  state = "fail"
  message = "신뢰가 모두 사라졌습니다. 다시 계획해 보세요."
 elif model.completed:
  if model.day == 3:
   state = "win"
   best = maxi(best, model.score)
   unlocked = 1
   checkpoint_score = 0
   checkpoint_trust = 3
   _save()
  else:
   state = "day_result"
   unlocked = model.day + 1
   checkpoint_score = model.score
   checkpoint_trust = model.trust
   _save()
 else:
  message = "%d번째 물때가 지나갔습니다. 출항 결과를 확인하세요." % model.tick
 _sound(880.0 if state == "win" else 440.0)
 queue_redraw()
func _sound(freq: float) -> void:
 if muted or sound == null:
  return
 var wav := AudioStreamWAV.new()
 wav.format = AudioStreamWAV.FORMAT_16_BITS
 wav.mix_rate = 22050
 wav.stereo = false
 var data := PackedByteArray()
 for i in 2400:
  var env := pow(1.0 - float(i) / 2400.0, 2.0)
  var sample := int(sin(float(i) * TAU * freq / 22050.0) * env * 4200.0)
  data.append(sample & 255)
  data.append((sample >> 8) & 255)
 wav.data = data
 sound.stream = wav
 sound.play()
func _text(t: String, x: float, y: float, size_px: int = 16, tint: Color = PAPER) -> void:
 draw_string(FONT, Vector2(x,y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, tint)
func _rect(r: Rect2, color: Color, outline: Color = Color.TRANSPARENT) -> void:
 draw_rect(r, color)
 if outline.a > 0:
  draw_rect(r, outline, false, 1.5)
func _button(label: String, r: Rect2, action: String, accent := false, enabled := true) -> void:
 _rect(r, FOAM if accent and enabled else SEA if enabled else Color("294653"), PAPER if enabled else MUTED)
 _text(label, r.position.x + 12, r.position.y + r.size.y * 0.65, 16 if r.size.x > 90 else 14, INK if accent and enabled else PAPER)
 if enabled:
  boxes.append({"rect":r,"action":action})
func _frame(w: float, h: float) -> void:
 draw_rect(Rect2(0,0,w,h), INK)
 for i in 14:
  var y := float(i) * 64.0 + sin(elapsed * 0.8 + i) * 3.0
  draw_line(Vector2(0,y), Vector2(w,y), Color("194151"), 1.0)
 for i in 12:
  draw_line(Vector2(float(i)*80.0,0),Vector2(float(i)*80.0,h),Color("163847"),1.0)
 for j in 12:
  var wx := fmod(float(j)*87.0 + elapsed * 12.0, w + 80.0) - 40.0
  draw_arc(Vector2(wx,h-14.0 + sin(elapsed + j)*4.0), 25, PI, TAU, 14, Color("2c7c80"), 2.0)
 _text("TIDE / 07", 14, 28, 13, FOAM)
 _text("조수표 부두", 14, 59, 27, PAPER)
 _text("SCHEDULE THE SEA", 15, 78, 11, MUTED)
 draw_line(Vector2(14,91),Vector2(w-14,91),FOAM,2.0)
func _ship(x: float, y: float, scale_factor: float) -> void:
 var p := PackedVector2Array([Vector2(x,y),Vector2(x+132*scale_factor,y),Vector2(x+105*scale_factor,y+30*scale_factor),Vector2(x+25*scale_factor,y+30*scale_factor)])
 draw_colored_polygon(p,CORAL)
 draw_rect(Rect2(x+28*scale_factor,y-21*scale_factor,55*scale_factor,21*scale_factor),PAPER)
 draw_rect(Rect2(x+40*scale_factor,y-34*scale_factor,24*scale_factor,13*scale_factor),FOAM)
 draw_line(Vector2(x+100*scale_factor,y-35*scale_factor),Vector2(x+100*scale_factor,y),PAPER,2.0)
 draw_colored_polygon(PackedVector2Array([Vector2(x+101*scale_factor,y-34*scale_factor),Vector2(x+118*scale_factor,y-28*scale_factor),Vector2(x+101*scale_factor,y-24*scale_factor)]),CORAL)
 for i in 3:
  draw_circle(Vector2(x+(42+i*24)*scale_factor,y+11*scale_factor),4*scale_factor,INK)
func _draw() -> void:
 var w := size.x
 var h := size.y
 if w <= 0 or h <= 0:
  return
 boxes.clear()
 _frame(w,h)
 if state == "menu":
  _draw_menu(w,h)
 elif state == "tutorial":
  _draw_tutorial(w,h)
 elif state == "planning":
  _draw_planning(w,h)
 else:
  _draw_result(w,h)
func _draw_menu(w: float, h: float) -> void:
 var mid := w / 2.0
 var top := maxf(110.0, h * 0.19)
 draw_circle(Vector2(mid, top+72), 98, Color("194e5d"))
 draw_arc(Vector2(mid,top+72), 99, 0, TAU, 64, FOAM, 2.0)
 _ship(mid-68,top+93,1.0)
 _text("물때를 읽고, 배를 맞이하세요", maxf(12,mid-124), top+223, 18, PAPER)
 _text("두 부두 · 여섯 물때 · 사흘의 항해", maxf(12,mid-123), top+253, 14, MUTED)
 var bw := minf(280,w-32)
 _button("항해 시작  →",Rect2(mid-bw/2,top+285,bw,52),"tutorial",true)
 if unlocked > 1:
  _button("%d일차 이어하기" % unlocked,Rect2(mid-bw/2,top+348,bw,48),"resume")
 _text("최고 수익 %02d     •     저장: 이 기기" % best, maxf(12,mid-126),minf(h-42,top+424),14,MUTED)
 _button("소리: %s" % ("끔" if muted else "켬"),Rect2(w-112,9,102,45),"mute")
func _draw_tutorial(w: float, h: float) -> void:
 var x := maxf(14,(w-520)/2)
 var top := maxf(112,h*0.17)
 _text("항만 관제 일지  /  01",x,top,16,FOAM)
 var lines := ["① 선박 선택 (키보드 1–5).","② 초록 칸 배정 (방향키+Enter).","③ 흘수 ≤ 부두 깊이 + 수위.","④ 두 칸 작업은 모두 깊어야 해요.","⑤ ▶ 진행 (Space) ×6턴.","늦거나 못 나가면 신뢰 -1."]
 for i in lines.size():
  _text(lines[i],x,top+42+i*49,14 if w < 390 else 17,PAPER if i < 5 else CORAL)
 _text("깊이 A=1  /  B=2     수위 1·2·3·2·1·2",x,top+354,14,FOAM)
 var bw := minf(300,w-28)
 _button("배치 시작  →",Rect2((w-bw)/2,minf(h-75,top+391),bw,52),"start",true)
func _draw_planning(w: float, h: float) -> void:
 var x := maxf(4,(w-650)/2)
 var cw := minf(w-2*x,650)
 _text("DAY %d / 3     ·     물때 %d / 6" % [model.day,model.tick+1],x+7,113,16,FOAM)
 _text("신뢰 %s     수익 %02d" % ["◆".repeat(model.trust),model.score],x+7,136,14,PAPER)
 _text(message.substr(0,43),x+7,160,13,CORAL if message.begins_with("불가") else MUTED)
 var y := 180.0 - scroll_y
 _text("입항 예정  /  선박을 선택하세요",x+8,y,15,FOAM)
 y += 14
 for i in model.boats.size():
  var b: Dictionary = model.boats[i]
  var r := Rect2(x+4,y+i*51,cw-8,46)
  var departed: bool = model.departed[i]
  var scheduled: bool = not model.placements[i].is_empty()
  _rect(r, Color("26706e") if selected == i and not departed else Color("254657") if scheduled else SEA, FOAM if selected == i and not departed else MUTED)
  var mark := "완" if departed else "▣" if scheduled else "%d" % (i+1)
  _text(mark,r.position.x+9,r.position.y+29,16,FOAM)
  _text(b.name,r.position.x+32,r.position.y+27,16,PAPER)
  var desc := "흘수%d  %d칸  도착%d  납기%d" % [b.draft,b.length,b.arrival+1,b.due+1]
  _text(desc,r.position.x+32,r.position.y+43,11,MUTED)
  if not departed:
   boxes.append({"rect":r,"action":"boat:%d" % i})
 y += model.boats.size()*51+25
 _text("수위  /  ① ② ③ ④ ⑤ ⑥",x+5,y-2,14,FOAM)
 var cell := clampf((cw-51)/6.0,44.0,84.0)
 var gridx := x+47
 var gy := y+10
 for t in 6:
  var r := Rect2(gridx+t*cell,gy,cell-2,39)
  _rect(r,Color("207279") if t == model.tick else Color("224355"),FOAM if t == model.tick else MUTED)
  _text("%d" % Model.TIDES[t],r.position.x+cell*0.37,r.position.y+25,17,PAPER)
  if t == model.tick:
   draw_line(Vector2(r.position.x+5,r.end.y-3),Vector2(r.end.x-5,r.end.y-3),CORAL,3)
 for berth in 2:
  _text("%s%d" % ["A" if berth == 0 else "B",Model.DEPTHS[berth]],x+7,gy+82+berth*54,15,PAPER)
  for t in 6:
   var r := Rect2(gridx+t*cell,gy+48+berth*54,cell-2,49)
   var occupant := -1
   for i in model.boats.size():
    if not model.placements[i].is_empty() and model.placements[i][0] == berth and t >= model.placements[i][1] and t < model.placements[i][1]+model.boats[i].length:
     occupant = i
   var allowed: bool = selected >= 0 and model.legal(selected,berth,t)
   var fill := Color("36575e") if t < model.tick else Color("358f7c") if allowed else Color("1c4152")
   if occupant >= 0:
    fill = CORAL if model.departed[occupant] else Color("d4ad76")
   _rect(r,fill,FOAM if allowed else MUTED)
   if berth == row and t == column:
    draw_rect(r.grow(-2),PAPER,false,2.5)
   _text("%d" % (occupant+1) if occupant >= 0 else "+" if allowed else "·",r.position.x+cell*0.32,r.position.y+31,22,INK if allowed or occupant >= 0 else MUTED)
   boxes.append({"rect":r,"action":"slot:%d:%d" % [berth,t]})
 var bottom_content := gy+164
 scroll_max = maxf(0,bottom_content-(h-83)+scroll_y)
 # Cover scrolled cards and grid behind the fixed status/header zone.
 _rect(Rect2(0,94,w,80),DEEP)
 _text("DAY %d / 3     ·     물때 %d / 6" % [model.day,model.tick+1],x+7,113,16,FOAM)
 _text("신뢰 %s     수익 %02d" % ["◆".repeat(model.trust),model.score],x+7,136,14,PAPER)
 _text(message.substr(0,19 if w < 390 else 43),x+7,160,13,CORAL if message.begins_with("불가") else MUTED)
 # Sticky controls stay usable even while the chart scrolls.
 _rect(Rect2(0,h-74,w,74),DEEP,FOAM)
 var gap := 5.0
 var bw := (cw-16)/3.0
 _button("▶ 진행",Rect2(x+4,h-65,bw,52),"advance",true)
 _button("되감기",Rect2(x+8+bw,h-65,bw,52),"rewind",false,model.rewind_available and not model.last_snapshot.is_empty())
 _button("× 취소",Rect2(x+12+2*bw,h-65,bw,52),"cancel",false,selected >= 0 and not model.placements[selected].is_empty() and not model.departed[selected])
 _button("♪",Rect2(w-51,9,42,45),"mute")
 if scroll_max > 0:
  _text("↕ 스크롤",w-85,173,12,FOAM)
func _draw_result(w: float, h: float) -> void:
 var x := maxf(16,(w-550)/2)
 var top := maxf(140,h*0.25)
 var label := "항해 완료" if state == "win" else "항만 폐쇄" if state == "fail" else "하루 정산"
 _text(label,x,top,32,FOAM if state != "fail" else CORAL)
 draw_line(Vector2(x,top+19),Vector2(w-x,top+19),FOAM,2)
 _text("DAY %d / 3" % model.day,x,top+71,18,MUTED)
 _text("수익  %02d     신뢰  %s" % [model.score,"◆".repeat(maxi(0,model.trust))],x,top+117,21,PAPER)
 _text("최고 기록  %02d" % best,x,top+157,16,MUTED)
 if state == "win":
  _text("모든 배가 바다로 돌아갔습니다.",x,top+207,17,FOAM)
 elif state == "fail":
  _text("다음에는 부두와 시간을 바꿔 보세요.",x,top+207,15,CORAL)
 else:
  _text("내일의 물때가 기다립니다.",x,top+207,16,FOAM)
 _ship(x+45,top+257,0.8)
 var bw := minf(300,w-32)
 _button("다음 날  →" if state == "day_result" else "처음부터 다시  →",Rect2((w-bw)/2,minf(h-79,top+330),bw,52),"next" if state == "day_result" else "restart",true)
func _activate(action: String) -> void:
 if action == "mute":
  muted = not muted
  _save()
 elif action == "tutorial": start_tutorial()
 elif action == "start": start_game()
 elif action == "resume": resume_game()
 elif action == "next": next_day()
 elif action == "restart": restart()
 elif action == "advance": next_tick()
 elif action == "rewind":
  if model.rewind():
   message = "직전 물때로 돌아왔습니다. 되감기는 하루 한 번."
 elif action == "cancel":
  if selected >= 0 and model.cancel(selected):
   message = "배정을 취소했습니다."
 elif action.begins_with("boat:"):
  selected = int(action.get_slice(":",1))
  if not model.placements[selected].is_empty():
   message = "배정된 선박입니다. × 취소 후 옮길 수 있어요."
  else:
   message = "%s 선택. 초록 칸이 가능한 시작 시각입니다." % model.boats[selected].name
  _sound(560)
 elif action.begins_with("slot:"):
  row = int(action.get_slice(":",1))
  column = int(action.get_slice(":",2))
  if selected >= 0 and model.assign(selected,row,column):
   message = "%s → %s 부두, %d번째 물때 배정!" % [model.boats[selected].name,"A" if row == 0 else "B",column+1]
   _sound(760)
   selected = -1
   for i in model.boats.size():
    if model.placements[i].is_empty() and not model.departed[i]:
     selected = i
     break
  else:
   message = "불가: 도착·수심·점유 또는 지난 시각을 확인하세요."
 queue_redraw()
func _hit(point: Vector2) -> void:
 if state == "planning" and point.y < 174 and point.y > 92:
  return
 for index in range(boxes.size()-1,-1,-1):
  var b: Dictionary = boxes[index]
  if b.rect.has_point(point):
   _activate(b.action)
   return
func _input(event: InputEvent) -> void:
 if event is InputEventMouseButton:
  if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
   scroll_y = minf(scroll_max,scroll_y+50)
   queue_redraw()
  elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
   scroll_y = maxf(0,scroll_y-50)
   queue_redraw()
  elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
   pointer_start = event.position
   pointer_drag = false
  elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
   if not pointer_drag: _hit(event.position)
 if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
  var delta_y: float = event.position.y-pointer_start.y
  if absf(delta_y)>10:
   pointer_drag = true
   scroll_y = clampf(scroll_y-delta_y,0,scroll_max)
   pointer_start = event.position
   queue_redraw()
 if event is InputEventScreenTouch:
  if event.pressed:
   pointer_start = event.position
   pointer_drag = false
  elif not pointer_drag:
   _hit(event.position)
 if event is InputEventScreenDrag:
  pointer_drag = true
  scroll_y = clampf(scroll_y-event.relative.y,0,scroll_max)
  queue_redraw()
func _unhandled_key_input(event: InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.echo:
  return
 var code: Key = event.keycode
 if state == "menu" and (code == KEY_ENTER or code == KEY_SPACE): start_tutorial()
 elif state == "tutorial" and (code == KEY_ENTER or code == KEY_SPACE): start_game()
 elif state == "day_result" and (code == KEY_ENTER or code == KEY_SPACE): next_day()
 elif (state == "win" or state == "fail") and (code == KEY_ENTER or code == KEY_SPACE): restart()
 elif state == "planning":
  if code >= KEY_1 and code <= KEY_5 and code-KEY_1 < model.boats.size():
   _activate("boat:%d" % (code-KEY_1))
  elif code == KEY_SPACE: next_tick()
  elif code == KEY_ESCAPE: _activate("cancel")
  elif code == KEY_BACKSPACE: _activate("rewind")
  elif code == KEY_LEFT or code == KEY_A: column = maxi(0,column-1)
  elif code == KEY_RIGHT or code == KEY_D: column = mini(5,column+1)
  elif code == KEY_UP or code == KEY_W: row = 0
  elif code == KEY_DOWN or code == KEY_S: row = 1
  elif code == KEY_ENTER: _activate("slot:%d:%d" % [row,column])
 queue_redraw()
