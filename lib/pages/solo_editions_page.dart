import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/pages/solo_pack_tile.dart';
import 'package:hitster_youtube/pages/solo_table.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

const _maxWidth = 1000.0;

/// Alle Versionen nach Land, mit Suche. Gibt die gewählte zurück oder
/// übergibt sie an [onOpen] und bleibt offen.
class SoloEditionsPage extends StatefulWidget {
  const SoloEditionsPage({
    super.key,
    this.selected,
    required this.songCounts,
    this.onOpen,
  });

  final SoloPack? selected;

  /// Anzahl Songs nach [SoloPack.id]
  final ValueListenable<Map<String, int>> songCounts;
  final ValueChanged<SoloPack>? onOpen;

  @override
  State<SoloEditionsPage> createState() => _SoloEditionsPageState();
}

class _SoloEditionsPageState extends State<SoloEditionsPage> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final words = _query.toLowerCase().split(' ');
    final countries = groupBy(
      SoloPack.editions.where(
        (pack) => words.every(pack.fullName(l10n).toLowerCase().contains),
      ),
      (pack) => pack.countryName(l10n)!,
    );
    // Im Deutschen stehen Deutschland und die Schweiz bewusst zuoberst
    final names = l10n.localeName == 'de'
        ? countries.keys
        : countries.keys.sorted();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const SoloTable(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    sideInset(context, _maxWidth) - 16,
                    8,
                    sideInset(context, _maxWidth),
                    12,
                  ),
                  child: Row(
                    children: [
                      const BackButton(color: Colors.white),
                      Expanded(
                        child: WhiteSearchField(
                          hint: l10n.searchEditions,
                          onChanged: (value) =>
                              setState(() => _query = value.trim()),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: countries.isEmpty
                      ? Center(
                          child: Text(
                            context.l10n.noEditionFound,
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        )
                      : CustomScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          slivers: [
                            for (final country in names) ...[
                              _buildCountry(country),
                              _buildGrid(countries[country]!),
                            ],
                            SliverPadding(
                              padding: EdgeInsets.only(
                                bottom:
                                    24 + MediaQuery.paddingOf(context).bottom,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountry(String country) => SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        sideInset(context, _maxWidth),
        16,
        sideInset(context, _maxWidth),
        10,
      ),
      child: Semantics(
        header: true,
        child: Text(
          country,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );

  Widget _buildGrid(List<SoloPack> packs) => SliverPadding(
    padding: EdgeInsets.symmetric(horizontal: sideInset(context, _maxWidth)),
    sliver: SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: (MediaQuery.sizeOf(context).width / 260).floor().clamp(
          2,
          4,
        ),
        mainAxisSpacing: 12,
        crossAxisSpacing: 14,
        childAspectRatio: 1.3,
      ),
      itemCount: packs.length,
      itemBuilder: (context, index) => ValueListenableBuilder(
        valueListenable: widget.songCounts,
        builder: (context, counts, _) => SoloPackTile(
          pack: packs[index],
          isSelected: packs[index].id == widget.selected?.id,
          songCount: counts[packs[index].id],
          onTap: () {
            if (widget.onOpen case final open?) {
              // Sonst klappt die Tastatur beim Zurückkehren wieder auf
              FocusScope.of(context).unfocus();
              open(packs[index]);
            } else {
              Navigator.pop(context, packs[index]);
            }
          },
        ),
      ),
    ),
  );
}
