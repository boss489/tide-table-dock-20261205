extends SceneTree
const Model = preload("res://schedule_model.gd")
var failures := 0
func check(ok: bool, description: String) -> void:
 if not ok:
  failures += 1
  push_error(description)
 else:
  print("PASS ", description)
func _initialize() -> void:
 var m = Model.new()
 check(m.day == 1 and m.boats.size() == 3, "day one has three boats")
 check(m.legal(0, 0, 0) and not m.legal(2, 0, 0), "draft / tide window")
 check(not m.legal(1, 0, 3) and m.legal(1, 1, 1), "continuous depth across two ticks")
 check(not m.legal(2, 1, 1) and m.legal(0, 1, 3), "arrival restriction and late placement")
 check(m.assign(0, 0, 0), "assign first boat")
 check(not m.assign(1, 0, 0), "overlap / arrival rejected")
 check(m.cancel(0) and m.assign(0, 1, 0), "cancel and reassign")
 check(m.tick == 0 and m.advance(), "advance one tick")
 check(m.tick == 1 and m.rewind(), "single rewind")
 check(m.tick == 0 and not m.rewind(), "rewind is limited")
 for d in range(1, 4):
  var solved = Model.new()
  solved.load_day(d)
  var path = solved.find_solution()
  check(path.size() == solved.boats.size(), "day %d has a full on-time solution" % d)
  for i in path.size():
   check(solved.assign(i, path[i][0], path[i][1]), "day %d boat %d legal placement" % [d, i])
  for i in 6:
   solved.advance()
  check(solved.completed and solved.trust == 3 and solved.score == solved.boats.size() * 2, "day %d all depart on time" % d)
 var bad = Model.new()
 for i in 6:
  bad.advance()
 check(bad.failed and bad.trust == 0, "three misses fail")
 var late = Model.new()
 check(late.assign(0, 0, 3), "late job allowed for penalty")
 for i in 4:
  late.advance()
 check(late.trust == 2 and late.score == 0, "late completion costs trust")
 print("MODEL FAILURES: ", failures)
 quit(1 if failures else 0)
