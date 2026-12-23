// 货币代码 → 显示符号。UI 层展示金额前缀用。
//
// 覆盖 26 种现金目录里的代码 + 加密稳定币（USDT/USDC）。

String currencySymbol(String currency) {
  switch (currency.toUpperCase()) {
    case 'CNY':
      return '¥';
    case 'USD':
    case 'USDT':
    case 'USDC':
      return '\$';
    case 'HKD':
      return 'HK\$';
    case 'EUR':
      return '€';
    case 'JPY':
      return '¥';
    case 'GBP':
      return '£';
    case 'CHF':
      return 'CHF ';
    case 'AUD':
      return 'A\$';
    case 'CAD':
      return 'C\$';
    case 'SGD':
      return 'S\$';
    case 'NZD':
      return 'NZ\$';
    case 'KRW':
      return '₩';
    case 'TWD':
      return 'NT\$';
    case 'THB':
      return '฿';
    case 'INR':
      return '₹';
    case 'RUB':
      return '₽';
    case 'TRY':
      return '₺';
    case 'BRL':
      return 'R\$';
    case 'MXN':
      return 'MX\$';
    case 'ZAR':
      return 'R';
    case 'AED':
      return 'د.إ ';
    case 'SAR':
      return '﷼';
    case 'IDR':
      return 'Rp';
    case 'MYR':
      return 'RM';
    case 'PHP':
      return '₱';
    case 'VND':
      return '₫';
    default:
      return '$currency ';
  }
}
