import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/services/currency_format.dart';

enum ChatTransactionType { sale, purchase }

class ChatTransactionMeta {
  final String label;
  final Color bgColor;
  final Color textColor;

  const ChatTransactionMeta({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });
}

// Table-driven lookup untuk intent dan styling chip saran transaksi
const Map<ChatTransactionType, ChatTransactionMeta> _chatTypeMetaMap = {
  ChatTransactionType.sale: ChatTransactionMeta(
    label: 'Penjualan',
    bgColor: Color(0xFFE3F1EA),
    textColor: Color(0xFF1A7552),
  ),
  ChatTransactionType.purchase: ChatTransactionMeta(
    label: 'Pembelian',
    bgColor: Color(0xFFF6EBE2),
    textColor: Color(0xFF9A5A2B),
  ),
};

const Map<String, ChatTransactionType> _intentKeywordMap = {
  'jual': ChatTransactionType.sale,
  'penjualan': ChatTransactionType.sale,
  'terjual': ChatTransactionType.sale,
  'laku': ChatTransactionType.sale,
  'beli': ChatTransactionType.purchase,
  'pembelian': ChatTransactionType.purchase,
  'restock': ChatTransactionType.purchase,
  'restok': ChatTransactionType.purchase,
  'kulakan': ChatTransactionType.purchase,
  'belanja': ChatTransactionType.purchase,
};

const Map<String, int> _amountUnitMultiplierMap = {
  'k': 1000,
  'rb': 1000,
  'ribu': 1000,
  'jt': 1000000,
  'juta': 1000000,
};

class ParsedChatTransaction {
  final String rawText;
  final ChatTransactionType type;
  final String itemSummary;
  final int? amount;

  const ParsedChatTransaction({
    required this.rawText,
    required this.type,
    required this.itemSummary,
    this.amount,
  });

  ChatTransactionMeta get meta => _chatTypeMetaMap[type]!;

  bool get isReadyToSubmit => itemSummary.isNotEmpty && (amount ?? 0) > 0;

  static final RegExp _amountRegex = RegExp(
    r'(rp\.?\s*)?(\d+(?:[.,]\d+)*)\s*(k|rb|ribu|jt|juta)?(?=\s|$)',
    caseSensitive: false,
  );
  static final RegExp _thousandsRegex = RegExp(r'^\d{1,3}([.,]\d{3})+$');

  static ParsedChatTransaction? parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    var working = trimmed;
    ChatTransactionType? detectedType;

    // 1. Cek kata kunci transaksi di awal kalimat
    final firstSpace = working.indexOf(' ');
    final firstToken =
        (firstSpace == -1 ? working : working.substring(0, firstSpace))
            .toLowerCase();
    if (_intentKeywordMap.containsKey(firstToken)) {
      detectedType = _intentKeywordMap[firstToken];
      working = firstSpace == -1 ? '' : working.substring(firstSpace + 1).trim();
    }

    // 2. Cari nominal dari belakang agar angka jumlah item (mis. "6") tidak salah baca
    int? parsedAmount;
    final matches = _amountRegex.allMatches(working).toList().reversed;
    for (final match in matches) {
      final hasRpPrefix = match.group(1) != null;
      final numberRaw = match.group(2) ?? '';
      final suffix = match.group(3)?.toLowerCase();
      final multiplier = suffix != null ? _amountUnitMultiplierMap[suffix] : null;

      int? candidate;
      if (multiplier != null) {
        final decimal = double.tryParse(numberRaw.replaceAll(',', '.'));
        if (decimal != null) candidate = (decimal * multiplier).round();
      } else {
        final isFormattedThousands = _thousandsRegex.hasMatch(numberRaw);
        final digitsOnly = numberRaw.replaceAll(RegExp(r'[.,]'), '');
        final integer = int.tryParse(digitsOnly);
        if (integer != null &&
            (hasRpPrefix || isFormattedThousands || integer >= 1000)) {
          candidate = integer;
        }
      }

      if (candidate != null && candidate > 0) {
        parsedAmount = candidate;
        working = working
            .replaceRange(match.start, match.end, '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        break;
      }
    }

    // Fallback bila belum menulis kata kunci di awal namun ada kata kunci di tengah
    if (detectedType == null) {
      for (final word in working.toLowerCase().split(RegExp(r'\s+'))) {
        if (_intentKeywordMap.containsKey(word)) {
          detectedType = _intentKeywordMap[word];
          break;
        }
      }
    }

    return ParsedChatTransaction(
      rawText: trimmed,
      type: detectedType ?? ChatTransactionType.sale,
      itemSummary: working,
      amount: parsedAmount,
    );
  }
}

class ChatTransactionBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasTransactionsToday;
  final bool showSavedStatus;
  final bool isSubmitting;
  final String examplePrompt;
  final VoidCallback onSubmit;
  final ValueChanged<String> onChanged;
  final VoidCallback onTapExample;

  const ChatTransactionBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hasTransactionsToday,
    required this.showSavedStatus,
    required this.isSubmitting,
    required this.examplePrompt,
    required this.onSubmit,
    required this.onChanged,
    required this.onTapExample,
  });

  static const Color _inputBarColor = Color(0xFF2B221D);
  static const Color _inactiveSendColor = Color(0xFF6E655E);
  static const Color _itemChipBg = Color(0xFFF3F1EE);
  static const Color _amountChipBg = Color(0xFFFDEEE5);
  static const Color _amountChipText = Color(0xFFC9530A);

  @override
  Widget build(BuildContext context) {
    final parsed = ParsedChatTransaction.parse(controller.text);
    final hasText = controller.text.trim().isNotEmpty;
    final showSuggestions = hasText && parsed != null;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.viewInsetsOf(context).bottom > 0 ? 10 : 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF0ECE7), width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showSuggestions) ...[
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 15,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Saran transaksi',
                  style: TextStyle(
                    fontFamily: 'Onest',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                  ),
                ),
                const Spacer(),
                const Text(
                  'Enter untuk menyimpan',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    color: Color(0xFF8A7F76),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _SuggestionChip(
                  label: parsed.meta.label,
                  bgColor: parsed.meta.bgColor,
                  textColor: parsed.meta.textColor,
                ),
                if (parsed.itemSummary.isNotEmpty)
                  _SuggestionChip(
                    label: parsed.itemSummary,
                    bgColor: _itemChipBg,
                    textColor: AppTheme.blackColor,
                  ),
                if (parsed.amount != null)
                  _SuggestionChip(
                    label: CurrencyFormat.convertToIdr(parsed.amount!),
                    bgColor: _amountChipBg,
                    textColor: _amountChipText,
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ] else ...[
            Row(
              children: [
                if (!hasTransactionsToday || focusNode.hasFocus) ...[
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 15,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 6),
                ],
                const Text(
                  'Chat transaksi',
                  style: TextStyle(
                    fontFamily: 'Onest',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF473E37),
                  ),
                ),
                const Spacer(),
                if (showSavedStatus)
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: Color(0xFF1A845C),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Transaksi tersimpan',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A845C),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],

          // Dark pill input bar
          Container(
            padding: const EdgeInsets.fromLTRB(18, 5, 6, 5),
            decoration: BoxDecoration(
              color: _inputBarColor,
              borderRadius: BorderRadius.circular(500),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    onSubmitted: (_) => onSubmit(),
                    textInputAction: TextInputAction.send,
                    cursorColor: AppTheme.primaryColor,
                    style: const TextStyle(
                      fontFamily: 'Onest',
                      fontSize: 14,
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: 'Ketik transaksi di sini...',
                      hintStyle: TextStyle(
                        fontFamily: 'Onest',
                        fontSize: 14,
                        color: Color(0xFFA79C93),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: (!hasText || isSubmitting) ? null : onSubmit,
                  borderRadius: BorderRadius.circular(500),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: hasText
                          ? AppTheme.primaryColor
                          : _inactiveSendColor,
                      shape: BoxShape.circle,
                    ),
                    child: isSubmitting
                        ? const Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            Icons.arrow_upward_rounded,
                            size: 20,
                            color: hasText
                                ? _inputBarColor
                                : const Color(0xFFCFC6BE),
                          ),
                  ),
                ),
              ],
            ),
          ),

          if (!showSuggestions) ...[
            const SizedBox(height: 8),
            if (!hasTransactionsToday)
              GestureDetector(
                onTap: onTapExample,
                child: Text(
                  'Coba: $examplePrompt',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _amountChipText,
                  ),
                ),
              )
            else
              const Text(
                'Catat penjualan dan pembelian lewat chat.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: Color(0xFF8A7F76),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _SuggestionChip({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(500),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Onest',
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}