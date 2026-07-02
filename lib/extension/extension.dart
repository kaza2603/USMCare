extension StringExtension on String? {
  String? toCurrencyFormat({var format = '\RM'}) {
    return format + this;
  }
}
