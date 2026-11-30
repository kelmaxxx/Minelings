# Project: Idle Pet Miner (Godot 4.3, GDScript, 3D, mobile portrait)

- Language: GDScript only. Use static typing (var x: int).
- Renderer: Mobile. Must run smoothly on cheap Android phones.
- Fixed orthogonal isometric camera. UI is 2D Control nodes.
- Folders: assets/models, assets/ui, scenes/, scripts/, data/
- All game data (pets, ores, areas, upgrades, themes) lives in data/ as
  Resources or JSON. Never hardcode stats in logic scripts.
- GameState is an autoload (coins, gems, pets, save/load).
- Keep scripts small. One responsibility per script.
- Do not edit .tscn files by hand unless I ask. Tell me which nodes to
  add in the editor instead.
- Explain every change briefly, because I'm learning.
