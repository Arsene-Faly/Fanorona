// lib/ui/widgets/rules_dialog.dart

import 'package:flutter/material.dart';
import '../../theme/fanorona_theme.dart';

class RulesDialog extends StatelessWidget {
  const RulesDialog({super.key});

  static void show(BuildContext context) {
    showDialog(context: context, builder: (_) => const RulesDialog());
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: FanoronaColors.panelBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: FanoronaColors.borderColor),
      ),
      child: Container(
        width: 480,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 8, 0),
              child: Row(
                children: [
                  Text(
                    'RÈGLES DU FANORONA',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: FanoronaColors.textMuted),
                  ),
                ],
              ),
            ),
            const Divider(color: FanoronaColors.borderColor, height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section(context, 'LE PLATEAU', '5 lignes × 9 colonnes = 45 intersections reliées par des lignes horizontales, verticales et diagonales.'),
                    _section(context, 'DISPOSITION INITIALE', '22 pions Blancs (bas) et 22 pions Noirs (haut). Les Blancs commencent toujours.'),
                    _section(context, 'DÉPLACEMENTS', 'Un pion se déplace d\'une intersection à une intersection adjacente vide, dans l\'une des 8 directions possibles.'),
                    _ruleBox(context, 'CAPTURE PAR POUSSÉE (Mivory)', 'Avancez vers un pion adverse : tous les pions ennemis alignés derrière lui dans la même direction sont capturés en un seul coup !', FanoronaColors.accent),
                    _ruleBox(context, 'CAPTURE PAR TRAÎNÉE (Misintona)', 'Éloignez-vous d\'un pion adverse aligné derrière vous : tous les pions ennemis alignés sont capturés.', FanoronaColors.accentGreen),
                    _ruleBox(context, 'CAPTURE OBLIGATOIRE', 'Si une capture est possible, vous DEVEZ capturer. Vous ne pouvez pas jouer un coup sans capture.', FanoronaColors.warningColor),
                    _ruleBox(context, 'RÈGLE DE SUCCESSION (AXE)', 'Après une capture, vous pouvez rejouer avec le MÊME pion — mais vous ne pouvez PAS revenir dans la direction exactement opposée au coup précédent (va-et-vient interdit). Changer d\'axe est autorisé.', FanoronaColors.chainPurple),
                    _section(context, 'FIN DE PARTIE', 'Le joueur qui perd tous ses pions a perdu. Pas de match nul dans la pratique traditionnelle.'),
                    _tip(context, '💡 Astuce : La ligne médiane (ligne 3) est stratégique car elle offre des captures dans toutes les directions !'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: FanoronaColors.gold, fontSize: 10)),
          const SizedBox(height: 4),
          Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: FanoronaColors.textPrimary, height: 1.5)),
        ],
      ),
    );
  }

  Widget _ruleBox(BuildContext context, String title, String body, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontSize: 10)),
          const SizedBox(height: 4),
          Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: FanoronaColors.textPrimary, height: 1.5)),
        ],
      ),
    );
  }

  Widget _tip(BuildContext context, String text) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: FanoronaColors.panelBg2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: FanoronaColors.borderColor),
      ),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: FanoronaColors.textMuted, height: 1.4, fontStyle: FontStyle.italic)),
    );
  }
}