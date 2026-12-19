import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import 'bill_data.dart';

class BillHeader extends StatelessWidget {
  const BillHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Text(
            '\u0965\u0965 \u0ab6\u0acd\u0ab0\u0ac0 \u0a97\u0aa3\u0ac7\u0ab6\u0abe\u0aaf \u0aa8\u0aae\u0a83 \u0965\u0965',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFFB71C1C),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'M. 97257 54672',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'SHIVAM AIR COOLER',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: const Color(0xFFB71C1C),
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFB71C1C),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            'All Type Of Cooler Sales & Service',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Nr. Ramapir Temple, Prakashnagar, Chandlodiya, Ahmedabad.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        const Divider(color: Colors.red, thickness: 1),
      ],
    );
  }
}

class BillItemsHeaderRow extends StatelessWidget {
  const BillItemsHeaderRow({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 13);
    return Row(
      children: [
        const SizedBox(width: 40),
        const Expanded(flex: 4, child: Text('Particulars', style: style)),
        const SizedBox(width: 6),
        const Expanded(
          flex: 1,
          child: Text('Qty', style: style, textAlign: TextAlign.center),
        ),
        const SizedBox(width: 6),
        const Expanded(
          flex: 1,
          child: Text('Rate', style: style, textAlign: TextAlign.center),
        ),
        const SizedBox(width: 6),
        const Expanded(
          flex: 1,
          child: Text('Amount', style: style, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

class BillTerms extends StatelessWidget {
  final int guaranteeMonths;

  const BillTerms({super.key, required this.guaranteeMonths});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: Color(0xFFB71C1C),
      fontWeight: FontWeight.bold,
      fontSize: 22,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '\u25cf \u0aae\u0acb\u0a9f\u0ab0 \u0aaa\u0a82\u0aaa \u0a97\u0ac7\u0ab0\u0a82\u0a9f\u0ac0  $guaranteeMonths months',
          style: style,
        ),
        const SizedBox(height: 10),
        Text(
          '\u25cf \u0a97\u0ac7\u0ab0\u0a82\u0a9f\u0ac0 \u0aae\u0abe\u0a82 \u0ab9\u0acb\u0ab5\u0abe \u0a9b\u0aa4\u0abe \u0a9c\u0acb \u0a95\u0ac1\u0ab2\u0ab0 \u0ab0\u0ac0\u0aaa\u0ac7\u0ab0 \u0a95\u0ab0\u0ab5\u0abe \u0aae\u0abe\u0aa3\u0ab8 \u0a98\u0ab0\u0ac7 \u0a86\u0ab5\u0ac7 \u0aa4\u0acb \u0a9a\u0abe\u0ab0\u0acd\u0a9c \u0ab2\u0ac7\u0ab5\u0abe\u0aae\u0abe\u0a82 \u0a86\u0ab5\u0ab6\u0ac7.',
          style: style,
        ),
        const SizedBox(height: 6),
        Text(
          '\u25cf \u0a95\u0ac1\u0ab2\u0ab0 \u0ab0\u0ac0\u0aaa\u0ac7\u0ab0\u0ac0\u0a82\u0a97 \u0a95\u0ab0\u0ab5\u0abe \u0aae\u0abe\u0aa3\u0ab8 \u0a98\u0ab0\u0ac7 \u0aa8\u0ab9\u0ac0\u0a82 \u0a86\u0ab5\u0ac7.',
          style: style,
        ),
        const SizedBox(height: 6),
        Text(
          '\u25cf \u0ab5\u0ac7\u0a9a\u0ac7\u0ab2\u0acb \u0aae\u0abe\u0ab2 \u0aaa\u0abe\u0a9b\u0acb \u0ab2\u0ac7\u0ab5\u0abe\u0aae\u0abe\u0a82 \u0a86\u0ab5\u0ab6\u0ac7 \u0aa8\u0ab9\u0ac0\u0a82.',
          style: style,
        ),
      ],
    );
  }
}

class BillTotalCard extends StatelessWidget {
  final double total;

  const BillTotalCard({super.key, required this.total});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.red.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFB71C1C)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TOTAL',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              total > 0 ? formatCurrency(total) : '\u20B9 \u2014',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class BillFooter extends StatelessWidget {
  const BillFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('This is an ESTIMATE.', style: style),
              Text('\u2022 Subject to Ahmedabad Jurisdiction', style: style),
              Text('\u2022 Fix Rate... Thanks...', style: style),
              Text(
                '\u2022 \u0ab5\u0ac7\u0a9a\u0ac7\u0ab2\u0acb \u0aae\u0abe\u0ab2 \u0aaa\u0abe\u0a9b\u0acb \u0ab2\u0ac7\u0ab5\u0abe\u0aae\u0abe\u0a82 \u0a86\u0ab5\u0ab6\u0ac7 \u0aa8\u0ab9\u0ac0\u0a82.',
                style: style,
              ),
              Text('E.\u0026.O.E.', style: style),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'For, SHIVAM AIR COOLER',
              style: style?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFB71C1C),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              '(Signature)',
              style: (style ?? const TextStyle(color: Colors.black)).copyWith(
                decoration: TextDecoration.overline,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class BillPrintDocument extends StatelessWidget {
  final BillData data;

  const BillPrintDocument({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFEFAF6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BillHeader(),
                _PrintCustomerInfo(data: data),
                _PrintItemsAndTerms(data: data),
                const SizedBox(height: 20),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BillTotalCard(total: data.total),
                const SizedBox(height: 12),
                const BillFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrintCustomerInfo extends StatelessWidget {
  final BillData data;

  const _PrintCustomerInfo({required this.data});

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyLarge;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFB71C1C)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Text(
                  'Date: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  data.date,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFB71C1C)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('M/s. ${data.customerName}', style: textStyle),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('Mo. ${data.customerPhone}', style: textStyle),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PrintItemsAndTerms extends StatelessWidget {
  final BillData data;

  const _PrintItemsAndTerms({required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFB71C1C)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BillItemsHeaderRow(),
            const SizedBox(height: 6),
            ...data.rows.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const SizedBox(width: 40),
                    Expanded(flex: 4, child: _PrintCell(text: row.particular)),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 1,
                      child: _PrintCell(
                        text: row.qty,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 1,
                      child: _PrintCell(
                        text: row.rate,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 1,
                      child: _PrintCell(
                        text: row.amount,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 16),
            BillTerms(guaranteeMonths: data.guaranteeMonths),
          ],
        ),
      ),
    );
  }
}

class _PrintCell extends StatelessWidget {
  final String text;
  final TextAlign textAlign;

  const _PrintCell({required this.text, this.textAlign = TextAlign.start});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Text(
        text,
        textAlign: textAlign,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
