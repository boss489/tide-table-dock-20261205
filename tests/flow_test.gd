extends SceneTree
const Game = preload("res://main.gd")
func _initialize() -> void:
 var g = Game.new()
 root.add_child(g)
 assert(g.state == "menu")
 g.start_tutorial()
 assert(g.state == "tutorial")
 g.start_game()
 assert(g.state == "planning" and g.model.day == 1)
 for day in range(1, 4):
  var path = g.model.find_solution()
  print("SOLUTION day %d: %s" % [day, str(path)])
  assert(path.size() == g.model.boats.size())
  for i in path.size():
   assert(g.model.assign(i, path[i][0], path[i][1]))
  for i in 6:
   g.next_tick()
  assert(g.state == ("win" if day == 3 else "day_result"))
  if day < 3:
   g.next_day()
   assert(g.model.day == day + 1)
 assert(g.model.score == 24)
 g.restart()
 assert(g.state == "planning" and g.model.score == 0)
 for i in 6:
  g.next_tick()
 assert(g.state == "fail")
 g.restart()
 assert(g.state == "planning" and g.model.trust == 3)
 print("PASS title/tutorial/3 days/win/fail/restart")
 quit()
