part of 'house_page.dart';

// ============================================================
// HOUSE DIALOGS — Dialogs et bottom sheets extraits de house_page
// ============================================================

// ── Dialog modification durée / capacité (pour le jour affiché) ──────────────
// L'accueil ne fait que des modifs du jour : la plage elle-même se modifie
// durablement dans la page des plages, accessible par le lien du dialogue.
// Renvoie true si l'utilisateur confirme.
Future<bool> _showModifDialog(
  BuildContext context, {
  required String title,
  required String preview,
  required String dayLabel,
  required VoidCallback onOpenPlages,
  bool hasReservations = false,
  bool isCapacity = false,
}) async {
  var openPlages = false;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      // Petits écrans : le contenu défile au lieu de déborder.
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _green.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preview,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.today_rounded,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        dayLabel,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (hasReservations) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _green.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_rounded, color: _green, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isCapacity
                          ? 'Seules les places libres seront ajustées. '
                              'Les réservations existantes sont préservées, '
                              'vos clients ne sont pas impactés.'
                          : 'Seuls les créneaux libres seront recalculés. '
                              'Les créneaux déjà réservés gardent leur '
                              'heure — vos clients ne sont pas impactés.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF2E5E3E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          Text(
            'Les autres jours ne changent pas. Pour modifier la plage '
            'durablement, passez par la page des plages.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          TextButton.icon(
            onPressed: () {
              openPlages = true;
              Navigator.pop(ctx, false);
            },
            style: TextButton.styleFrom(
              foregroundColor: _green,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.edit_calendar_rounded, size: 16),
            label: const Text(
              'Modifier durablement → page des plages',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: _green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Confirmer',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
  // Navigation lancée APRÈS la fermeture du dialogue.
  if (openPlages) onOpenPlages();
  return confirmed == true;
}

// ── Bottom sheet : ajout rapide via FAB — carousel des créneaux disponibles ───
// ── Nom du client, FACULTATIF (inscription au guichet) ───────────────────────
// « Inscrire » seul suffit : le serveur attribue un numéro de passage. Le
// champ n'est donc pas affiché d'office (il laissait croire le nom
// obligatoire) : une bande « + Ajouter un nom », cliquable sur toute sa
// largeur, l'ouvre — et le clavier avec, puisqu'on a choisi d'écrire.
// Partagé par le « + » (_QuickAddSheet) et le panneau d'un créneau.
class _OptionalClientName extends StatelessWidget {
  final bool open;
  final TextEditingController controller;
  final bool showNameHint;
  final VoidCallback onOpen;

  const _OptionalClientName({
    required this.open,
    required this.controller,
    required this.showNameHint,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    if (open) {
      return TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Nom du client',
          hintText: showNameHint ? 'Ex : Jean Dupont' : null,
          prefixIcon: const Icon(Icons.person_outline_rounded),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: TextButton(
        onPressed: onOpen,
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xFFF1F5F2),
          foregroundColor: const Color(0xFF3F7A51),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          '+ Ajouter un nom',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _QuickAddSheet extends StatefulWidget {
  final _QueueAgenda queue;
  final List<AgendaSlot> availableSlots;
  final DateFormat timeFormat;
  final Future<void> Function(String name, AgendaSlot slot) onConfirm;

  /// Affiche l'exemple « Ex : Jean Dupont » (5 premières inscriptions).
  final bool showNameHint;

  const _QuickAddSheet({
    required this.queue,
    required this.availableSlots,
    required this.timeFormat,
    required this.onConfirm,
    this.showNameHint = true,
  });

  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  final _nameController = TextEditingController();
  bool _nameOpen = false;
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  AgendaSlot get _currentSlot => widget.availableSlots[_currentIndex];

  @override
  Widget build(BuildContext context) {
    final total = widget.availableSlots.length;
    final bottomPadding =
        28.0 + MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Titre
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5ED),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.person_add_rounded,
                    color: _green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Ajouter un client',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Carousel des créneaux disponibles
            SizedBox(
              height: 76,
              child: PageView.builder(
                controller: _pageController,
                itemCount: total,
                onPageChanged: (i) => setState(() => _currentIndex = i),
                itemBuilder: (context, index) {
                  final slot = widget.availableSlots[index];
                  final remaining = slot.capacity - slot.reserved;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5ED),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: _green.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded,
                              color: _green, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${widget.timeFormat.format(slot.start)} – ${widget.timeFormat.format(slot.end)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  widget.queue.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$remaining pl.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: _green,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Indicateur de position + hint de swipe
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (total > 1)
                  Icon(Icons.swipe_rounded,
                      size: 13, color: Colors.grey.shade400),
                if (total > 1) const SizedBox(width: 4),
                Text(
                  total > 1
                      ? '${_currentIndex + 1} / $total disponibles'
                      : '1 créneau disponible',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            _OptionalClientName(
              open: _nameOpen,
              controller: _nameController,
              showNameHint: widget.showNameHint,
              onOpen: () => setState(() => _nameOpen = true),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final name = _nameController.text.trim();
                  final slot = _currentSlot;
                  Navigator.pop(context);
                  await widget.onConfirm(name, slot);
                },
                icon: const Icon(Icons.check_rounded, color: Colors.white),
                label: const Text(
                  'Inscrire',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
