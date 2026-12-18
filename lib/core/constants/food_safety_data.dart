class FoodSafetyItem {
  final String name;
  final String category; // 水果 | 饮品 | 海鲜肉类 | 蔬菜谷物 | 零食调料
  final String level; // safe | caution | avoid
  final String tip;

  const FoodSafetyItem({
    required this.name,
    required this.category,
    required this.level,
    required this.tip,
  });
}

class FoodSafetyData {
  FoodSafetyData._();

  static const List<FoodSafetyItem> items = [
    // 水果
    FoodSafetyItem(name: '苹果', category: '水果', level: 'safe', tip: '富含果胶与维生素，每日 1 个非常合适。'),
    FoodSafetyItem(name: '蓝莓', category: '水果', level: 'safe', tip: '富含花青素与抗氧化成分，清洗干净放心吃。'),
    FoodSafetyItem(name: '猕猴桃', category: '水果', level: 'safe', tip: '维 C 与叶酸含量高，但脾胃虚寒者别一次吃太多。'),
    FoodSafetyItem(name: '牛油果', category: '水果', level: 'safe', tip: '优质不饱和脂肪酸与叶酸，热量较高每天半个即可。'),
    FoodSafetyItem(name: '草莓', category: '水果', level: 'safe', tip: '流水冲洗干净后放心食用，富含维 C。'),
    FoodSafetyItem(name: '樱桃 / 车厘子', category: '水果', level: 'safe', tip: '补铁助消化，注意控制单次量避免糖分过高。'),
    FoodSafetyItem(name: '香蕉', category: '水果', level: 'safe', tip: '含钾丰富有助于缓解孕期抽筋和便秘。'),
    FoodSafetyItem(name: '橙子 / 柚子', category: '水果', level: 'safe', tip: '酸甜开胃缓解孕吐，每天 1~2 个为宜。'),
    FoodSafetyItem(name: '西瓜', category: '水果', level: 'caution', tip: '升糖指数较高，切勿吃冰镇西瓜，妊娠糖尿病需严格控制。'),
    FoodSafetyItem(name: '荔枝 / 龙眼', category: '水果', level: 'caution', tip: '含糖量高易上火，每次 3~5 颗解馋即可，勿空腹大量吃。'),
    FoodSafetyItem(name: '芒果 / 菠萝', category: '水果', level: 'caution', tip: '易过敏水果，孕前不过敏可适量食用，注意糖分。'),
    FoodSafetyItem(name: '榴莲', category: '水果', level: 'caution', tip: '热量与糖分极高，易致体重增长过快，偶尔吃 1 小块即可。'),
    FoodSafetyItem(name: '山楂', category: '水果', level: 'avoid', tip: '活血化瘀且可能刺激子宫收缩，孕早期及有先兆流产史建议避免。'),
    FoodSafetyItem(name: '未熟透木瓜', category: '水果', level: 'avoid', tip: '青木瓜含木瓜蛋白酶可能引起宫缩；完全熟透的木瓜可少量吃。'),

    // 饮品
    FoodSafetyItem(name: '温白开水 / 矿泉水', category: '饮品', level: 'safe', tip: '最佳饮品，每天建议饮水 1500~1700ml。'),
    FoodSafetyItem(name: '巴氏杀菌纯牛奶', category: '饮品', level: 'safe', tip: '优质钙和蛋白质来源，每天建议 300~500ml。'),
    FoodSafetyItem(name: '无糖酸奶', category: '饮品', level: 'safe', tip: '补钙且助肠道消化，选配料表干净、巴氏杀菌产品。'),
    FoodSafetyItem(name: '豆浆（彻底煮熟）', category: '饮品', level: 'safe', tip: '植物蛋白丰富，务必彻底煮沸消除皂素。'),
    FoodSafetyItem(name: '椰子水', category: '饮品', level: 'safe', tip: '天然补充电解质，选无额外加糖的常温款适量喝。'),
    FoodSafetyItem(name: '咖啡 / 美式 / 拿铁', category: '饮品', level: 'caution', tip: '每日咖啡因建议不超过 200mg（约 1 小杯拿铁），避免空腹或晚间喝。'),
    FoodSafetyItem(name: '奶茶 / 轻乳茶', category: '饮品', level: 'caution', tip: '含糖和咖啡因，解馋可选无糖/三分糖、去冰、小杯，偶尔喝。'),
    FoodSafetyItem(name: '绿茶 / 红茶（淡茶）', category: '饮品', level: 'caution', tip: '含少量咖啡因且茶多酚影响铁吸收，饭后 1 小时可少量喝淡茶。'),
    FoodSafetyItem(name: '蜂蜜水', category: '饮品', level: 'caution', tip: '孕妈可以适量喝缓解便秘，但血糖偏高者需避免。'),
    FoodSafetyItem(name: '酒类 / 米酒 / 醪糟', category: '饮品', level: 'avoid', tip: '酒精可通过胎盘影响胎儿神经发育，整个孕期建议滴酒不沾。'),
    FoodSafetyItem(name: '未经杀菌生鲜奶', category: '饮品', level: 'avoid', tip: '存在李斯特菌感染风险，切勿饮用未经过巴氏杀菌的生奶。'),
    FoodSafetyItem(name: '功能饮料 / 红牛', category: '饮品', level: 'avoid', tip: '咖啡因和牛磺酸含量高，不建议孕期饮用。'),

    // 海鲜肉类
    FoodSafetyItem(name: '三文鱼（彻底煮熟）', category: '海鲜肉类', level: 'safe', tip: '低汞且富含 DHA，每周吃 2 次熟三文鱼非常有益胎儿大脑发育。'),
    FoodSafetyItem(name: '基围虾 / 对虾', category: '海鲜肉类', level: 'safe', tip: '高蛋白低脂且补钙，彻底煮熟后放心吃。'),
    FoodSafetyItem(name: '瘦牛肉 / 瘦猪肉', category: '海鲜肉类', level: 'safe', tip: '补血红素铁的绝佳来源，务必全熟切勿吃半生牛排。'),
    FoodSafetyItem(name: '鸡肉 / 鸭肉', category: '海鲜肉类', level: 'safe', tip: '优质蛋白，去皮烹饪更清爽不油腻。'),
    FoodSafetyItem(name: '鸡蛋（全熟）', category: '海鲜肉类', level: 'safe', tip: '富含胆碱与优质蛋白，切记不要吃溏心蛋或生鸡蛋。'),
    FoodSafetyItem(name: '鲈鱼 / 鳕鱼', category: '海鲜肉类', level: 'safe', tip: '刺少低汞，清蒸食用非常营养。'),
    FoodSafetyItem(name: '螃蟹 / 大闸蟹', category: '海鲜肉类', level: 'caution', tip: '并非绝对禁忌，只要新鲜、彻底蒸熟且不过敏，可少量吃 1 只（少吃蟹黄）。'),
    FoodSafetyItem(name: '猪肝 / 鸡肝', category: '海鲜肉类', level: 'caution', tip: '补铁极佳但维生素 A 含量很高，每周吃 1~2 次、每次约 50g 即可。'),
    FoodSafetyItem(name: '生鱼片 / 刺身 / 醉蟹', category: '海鲜肉类', level: 'avoid', tip: '存在寄生虫、李斯特菌与副溶血性弧菌风险，孕期严禁生食海鲜。'),
    FoodSafetyItem(name: '鲨鱼 / 剑鱼 / 金枪鱼(大型)', category: '海鲜肉类', level: 'avoid', tip: '大型肉食鱼类重金属汞含量高，孕期应避免食用。'),
    FoodSafetyItem(name: '溏心蛋 / 生腌 / 几分熟牛排', category: '海鲜肉类', level: 'avoid', tip: '沙门氏菌与弓形虫风险高，肉蛋类必须彻底加热至全熟。'),
    FoodSafetyItem(name: '即食冷切火腿 / 沙拉冷肉', category: '海鲜肉类', level: 'avoid', tip: '冷藏即食肉类易滋生李斯特菌，务必充分加热至冒热气再吃。'),

    // 蔬菜谷物
    FoodSafetyItem(name: '西兰花 / 菠菜', category: '蔬菜谷物', level: 'safe', tip: '富含天然叶酸与膳食纤维，菠菜焯水去草酸更佳。'),
    FoodSafetyItem(name: '番茄 / 胡萝卜', category: '蔬菜谷物', level: 'safe', tip: '维生素丰富，生吃务必洗净，熟吃更易吸收番茄红素。'),
    FoodSafetyItem(name: '燕麦 / 糙米 / 藜麦', category: '蔬菜谷物', level: 'safe', tip: '低 GI 优质主食，控糖、防便秘效果极好。'),
    FoodSafetyItem(name: '红薯 / 玉米 / 山药', category: '蔬菜谷物', level: 'safe', tip: '替代部分精米白面，增加饱腹感且营养全面。'),
    FoodSafetyItem(name: '豆腐 / 豆制品', category: '蔬菜谷物', level: 'safe', tip: '优质植物蛋白和钙来源，日常放心吃。'),
    FoodSafetyItem(name: '薏米 / 薏仁', category: '蔬菜谷物', level: 'caution', tip: '传统认为偏凉且有轻微滑利作用，孕早期建议少吃或不吃。'),
    FoodSafetyItem(name: '未洗净生菜沙拉', category: '蔬菜谷物', level: 'avoid', tip: '外面买的不确定清洗度的生食沙拉可能有李斯特菌/寄生虫风险。'),

    // 零食调料
    FoodSafetyItem(name: '原味核桃 / 巴旦木', category: '零食调料', level: 'safe', tip: '富含健康脂肪与脑部营养，每天一小把（约 20g）即可。'),
    FoodSafetyItem(name: '苏打饼干 / 全麦面包', category: '零食调料', level: 'safe', tip: '缓解孕早期恶心反胃、两餐之间垫肚子的好选择。'),
    FoodSafetyItem(name: '黑巧克力（少量）', category: '零食调料', level: 'caution', tip: '含少量咖啡因和糖分，偶尔吃 1~2 小块舒缓心情完全没问题。'),
    FoodSafetyItem(name: '火锅 / 麻辣烫', category: '零食调料', level: 'caution', tip: '可以解馋！注意选清汤/番茄/微辣锅底，肉类务必涮透全熟，少蘸高盐油碟。'),
    FoodSafetyItem(name: '冰淇淋 / 雪糕', category: '零食调料', level: 'caution', tip: '少量慢吃解馋不会伤胎，但高糖高脂且易刺激肠胃引起腹泻，血糖高者慎吃。'),
    FoodSafetyItem(name: '桂皮 / 八角 / 花椒', category: '零食调料', level: 'caution', tip: '日常做菜少量调味完全安全，无需过度焦虑，避免大剂量药膳即可。'),
    FoodSafetyItem(name: '软质未杀菌奶酪（布里/蓝纹）', category: '零食调料', level: 'avoid', tip: '未经巴氏杀菌的软奶酪有李斯特菌风险，选包装标注巴氏杀菌的硬奶酪。'),
  ];
}
