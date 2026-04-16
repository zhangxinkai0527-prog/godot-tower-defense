# 架构说明

## 核心模块

- `DataRepository`
  - 启动时加载 `data/` 下 JSON
  - 提供塔、敌人、波次、时代配置查询
- `EraSystem`
  - 管理当前时代 `current_era_id`
  - 暴露 `switch_era(next_era_id)` 供未来演示使用
  - 当前用于第 4 波开始前从 `faith` 切到 `trade`
- `GameState`
  - 管理金币、基地生命、当前波次、胜负状态
  - 通过 signal 推动 HUD 更新
- `WaveManager`
  - 按 `waves.json` 与当前时代敌人池生成敌人
  - 将敌人生成在地图边缘并推进至核心
- `BuildSystem`
  - 响应地图点击，验证位置合法性、花费并实例化塔
  - 建造时读取当前时代可用塔池
- `TowerBase`
  - 自动索敌、攻击、面向目标
  - 支持时代切换时替换为新塔数据与新外观
- `PathEnemy`
  - 从出生点直线移动到核心、受伤、死亡、漏怪
  - 读取敌人视觉配置以区分时代风格

## 数据约束

### tower

- `id`
- `name`
- `cost`
- `range`
- `damage`
- `attack_speed`
- `targeting`
- `effect_tags`

### enemy

- `id`
- `name`
- `max_hp`
- `speed`
- `reward`
- `tags`

### wave

- `id`
- `start_delay`
- `interval`
- `entries[]`

### era

- `id`
- `name`
- `tower_pool[]`
- `enemy_pool[]`
- `ui_theme`

## MVP 取舍

- 先用即时命中，不做实体子弹
- 不做复杂寻路，敌人先直线冲核心
- 不做完整塔选择面板，默认建造当前时代塔池第一座塔
- 不做建筑阻挡与地形阻挡，只做距离合法性校验
- 时代切换先采用固定波次触发，验证视觉和内容切换是否成立
