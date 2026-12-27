import 'package:material_ui/material_ui.dart';

import '../../../../database/database.dart';
import '../../../measurements/domain/anatomical_diagram_models.dart';

/// Opens a fast, grouped, searchable modal sheet to pick any of the 31
/// supported clinical measurement & 3D anatomical models.
Future<DiagramFamily?> showClinicalModelPickerSheet(
  BuildContext context, {
  required DiagramFamily current,
  String title = 'Select closest anatomical model',
}) {
  return showModalBottomSheet<DiagramFamily>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext ctx) {
      return _ModelPickerSheet(current: current, title: title);
    },
  );
}

class _ModelPickerSheet extends StatefulWidget {
  const _ModelPickerSheet({required this.current, required this.title});

  final DiagramFamily current;
  final String title;

  @override
  State<_ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends State<_ModelPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String q = _query.trim().toLowerCase();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (BuildContext ctx, ScrollController scrollCtrl) {
        final List<Widget> rows = <Widget>[];
        for (final DiagramGroup group in DiagramGroup.values) {
          final List<DiagramFamily> matches =
              DiagramFamily.values
                  .where(
                    (DiagramFamily f) =>
                        f.group == group &&
                        (q.isEmpty ||
                            f.shortLabel.toLowerCase().contains(q) ||
                            f.longitudinalTitle.toLowerCase().contains(q) ||
                            f.value.toLowerCase().contains(q) ||
                            group.label.toLowerCase().contains(q)),
                  )
                  .toList();
          if (matches.isEmpty) continue;
          rows.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Text(
                group.label.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
          for (final DiagramFamily f in matches) {
            final bool selected = f == widget.current;
            rows.add(
              ListTile(
                dense: true,
                selected: selected,
                leading: Icon(
                  f.isTransverseSpinal
                      ? Icons.straighten_rounded
                      : f.isOrthotic
                      ? Icons.accessibility_new_rounded
                      : Icons.medical_services_outlined,
                  size: 20,
                  color:
                      selected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                ),
                title: Text(
                  f.shortLabel,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  '${f.longitudinalTitle} • 3D: ${f.preferred3dModel.label}',
                  style: theme.textTheme.bodySmall,
                ),
                trailing:
                    selected
                        ? Icon(
                          Icons.check_circle_rounded,
                          color: theme.colorScheme.primary,
                        )
                        : null,
                onTap: () => Navigator.of(ctx).pop(f),
              ),
            );
          }
        }

        return Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${DiagramFamily.values.length} models',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                key: const ValueKey<String>('model_picker_search'),
                controller: _searchCtrl,
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  hintText: 'Search model (e.g. AE, HD, CTEV, Halo, Finger)...',
                  suffixIcon:
                      _query.isEmpty
                          ? null
                          : IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 16),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          ),
                ),
                onChanged: (String v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child:
                  rows.isEmpty
                      ? Center(
                        child: Text(
                          'No matching model found.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                      : ListView(controller: scrollCtrl, children: rows),
            ),
          ],
        );
      },
    );
  }
}

/// Live searchable type-ahead Device Type selector with custom brace entry
/// and a closest-model picker covering all 31 supported P&O diagram & 3D models.
class SearchableDeviceField extends StatefulWidget {
  const SearchableDeviceField({
    super.key,
    required this.allDevices,
    required this.categoriesById,
    required this.activeDomain,
    required this.selectedDeviceId,
    required this.customDeviceName,
    required this.activeDiagramFamily,
    required this.onCatalogDeviceSelected,
    required this.onCustomDeviceEntered,
    required this.onClosestModelChanged,
    this.labelText = 'Device type (search or type custom)',
    this.fieldKey,
  });

  final List<Device> allDevices;
  final Map<String, DeviceCategory> categoriesById;
  final String activeDomain;
  final String? selectedDeviceId;
  final String? customDeviceName;
  final DiagramFamily activeDiagramFamily;
  final ValueChanged<Device> onCatalogDeviceSelected;
  final ValueChanged<String> onCustomDeviceEntered;
  final ValueChanged<DiagramFamily> onClosestModelChanged;
  final String labelText;
  final Key? fieldKey;

  @override
  State<SearchableDeviceField> createState() => _SearchableDeviceFieldState();
}

class _SearchableDeviceFieldState extends State<SearchableDeviceField> {
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _showSuggestions = false;

  bool get _isCustom =>
      widget.selectedDeviceId == null &&
      widget.customDeviceName != null &&
      widget.customDeviceName!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _syncText();
    _focus.addListener(() {
      if (mounted) {
        setState(() => _showSuggestions = _focus.hasFocus);
      }
    });
  }

  @override
  void didUpdateWidget(covariant SearchableDeviceField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus &&
        (oldWidget.selectedDeviceId != widget.selectedDeviceId ||
            oldWidget.customDeviceName != widget.customDeviceName)) {
      _syncText();
    }
  }

  void _syncText() {
    if (widget.selectedDeviceId != null) {
      for (final Device d in widget.allDevices) {
        if (d.id == widget.selectedDeviceId) {
          _ctrl.text = d.name;
          return;
        }
      }
    }
    if (widget.customDeviceName != null &&
        widget.customDeviceName!.trim().isNotEmpty) {
      _ctrl.text = widget.customDeviceName!.trim();
    } else {
      _ctrl.clear();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<Device> _filterDevices(String query) {
    final String q = query.trim().toLowerCase();
    final List<Device> active = <Device>[];
    final List<Device> other = <Device>[];
    for (final Device d in widget.allDevices) {
      final DeviceCategory? cat = widget.categoriesById[d.categoryId];
      final bool matches =
          q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.code.toLowerCase().contains(q) ||
          (cat?.name.toLowerCase().contains(q) ?? false);
      if (!matches) continue;
      if ((cat?.domain ?? widget.activeDomain) == widget.activeDomain) {
        active.add(d);
      } else {
        other.add(d);
      }
    }
    return <Device>[...active, ...other];
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String typed = _ctrl.text.trim();
    final List<Device> matches = _filterDevices(typed);
    final bool exactMatch = matches.any(
      (Device d) => d.name.toLowerCase() == typed.toLowerCase(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TextField(
          key: widget.fieldKey,
          controller: _ctrl,
          focusNode: _focus,
          decoration: InputDecoration(
            labelText: widget.labelText,
            hintText: 'Type e.g. AE, HD, AFO, CTEV, Halo, Finger...',
            prefixIcon: const Icon(Icons.search_rounded, size: 18),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (_ctrl.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear device search',
                    icon: const Icon(Icons.clear_rounded, size: 16),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() => _showSuggestions = true);
                    },
                  ),
                IconButton(
                  tooltip: _showSuggestions ? 'Hide list' : 'Show devices',
                  icon: Icon(
                    _showSuggestions
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                  ),
                  onPressed: () {
                    if (_showSuggestions) {
                      _focus.unfocus();
                    } else {
                      _focus.requestFocus();
                    }
                    setState(() => _showSuggestions = !_showSuggestions);
                  },
                ),
              ],
            ),
          ),
          onChanged: (_) => setState(() => _showSuggestions = true),
          onSubmitted: (String val) {
            final String clean = val.trim();
            if (clean.isEmpty) return;
            final Device? exact = matches.cast<Device?>().firstWhere(
              (d) => d?.name.toLowerCase() == clean.toLowerCase(),
              orElse: () => null,
            );
            if (exact != null) {
              widget.onCatalogDeviceSelected(exact);
            } else {
              widget.onCustomDeviceEntered(clean);
            }
            _focus.unfocus();
            setState(() => _showSuggestions = false);
          },
        ),
        if (_showSuggestions)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Material(
              color: theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  children: <Widget>[
                    if (typed.isNotEmpty && !exactMatch)
                      ListTile(
                        key: const ValueKey<String>('use_custom_device_option'),
                        dense: true,
                        leading: Icon(
                          Icons.add_circle_outline_rounded,
                          color: theme.colorScheme.primary,
                          size: 18,
                        ),
                        title: Text(
                          'Use "$typed" as custom brace / device',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: const Text(
                          'Choose closest diagram & 3D model next',
                        ),
                        onTap: () {
                          widget.onCustomDeviceEntered(typed);
                          _focus.unfocus();
                          setState(() => _showSuggestions = false);
                        },
                      ),
                    ...matches.take(12).map((Device d) {
                      final DeviceCategory? cat =
                          widget.categoriesById[d.categoryId];
                      final bool isOtherDomain =
                          cat != null && cat.domain != widget.activeDomain;
                      final bool selected = d.id == widget.selectedDeviceId;
                      return ListTile(
                        dense: true,
                        selected: selected,
                        title: Text(
                          d.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          '${d.code} • ${cat?.name ?? ''}${isOtherDomain ? ' (${cat.domain})' : ''}',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing:
                            selected
                                ? Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                )
                                : null,
                        onTap: () {
                          _ctrl.text = d.name;
                          widget.onCatalogDeviceSelected(d);
                          _focus.unfocus();
                          setState(() => _showSuggestions = false);
                        },
                      );
                    }),
                    if (matches.isEmpty && typed.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('No devices found.'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (_isCustom) ...<Widget>[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.tune_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Custom device • Closest model: ${widget.activeDiagramFamily.shortLabel}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey<String>('choose_closest_model_btn'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () async {
                    final DiagramFamily? picked =
                        await showClinicalModelPickerSheet(
                          context,
                          current: widget.activeDiagramFamily,
                          title: 'Closest diagram & 3D model for custom device',
                        );
                    if (picked != null) {
                      widget.onClosestModelChanged(picked);
                    }
                  },
                  child: const Text('Change model'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
