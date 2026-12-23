// 行情数据来源枚举，供 PriceCache / 诊断使用。

enum PriceSource {
  yahoo, // 美股 / ETF / 港股
  binance, // 加密（报价）
  coingecko, // 加密（搜索；spot coin 列表，无币对噪音）
  eastmoney, // 基金 / A 股
  metal, // 贵金属
  manual, // "其他"类，用户手填估值
}
