import 'dart:async' show unawaited;
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/clinical_card.dart';
import '../../../core/widgets/clinical_empty_state.dart';
import '../../../core/widgets/clinical_loading_state.dart';
import '../../../database/daos/cases_dao.dart';
import '../../../database/database.dart';
import '../../../shared/themes/app_colors.dart';
import '../../../shared/themes/app_typography.dart';
import '../../cases/presentation/case_providers.dart';
import '../../measurements/domain/anatomical_diagram_models.dart';
import '../domain/anatomy_models.dart';
import 'anatomy_3d_painter.dart';
import 'anatomy_providers.dart';
import 'ecorche_3d_atlas_view.dart';

/// Interactive 3D Anatomy Studio (Part 10).
class AnatomyStudioScreen extends ConsumerStatefulWidget {
  const AnatomyStudioScreen({
    super.key,
    required this.caseId,
    this.highlightLandmarkCode,
    this.initialModelId,
  });

  final String caseId;
  final String? highlightLandmarkCode;
  final String? initialModelId;

  @override
  ConsumerState<AnatomyStudioScreen> createState() =>
      _AnatomyStudioScreenState();
}

class _AnatomyStudioScreenState extends ConsumerState<AnatomyStudioScreen> {
  late AnatomyModelId _modelId;
  AnatomyCameraState _camera = const AnatomyCameraState();
  bool _showLandmarks = true;
  bool _showPlane = false;
  double _planeY = 0.0;
  AnatomyDisplayMode _displayMode = AnatomyDisplayMode.tissueAndBones;
  AnatomyLevelFilter _levelFilter = AnatomyLevelFilter.full;
  String _sideFilter = 'all'; // all | right | left
  String? _selectedLandmarkId;
  String? _connectStartLandmarkId;
  bool _placeCustomMode = false;
  bool _seeded = false;
  bool _autoSelectedModel = false;

  // Interactive 664-mesh Écorché + Ligaments 3D Atlas state
  late bool _useAtlas3d;
  final GlobalKey<Ecorche3dAtlasViewState> _atlasKey =
      GlobalKey<Ecorche3dAtlasViewState>();
  final TextEditingController _structureSearchCtrl = TextEditingController();
  bool _showBones = true;
  bool _showCartilage = true;
  bool _showSuperficialMuscles = true;
  bool _showDeepMuscles = true;
  bool _showLigaments = true;
  double _muscleOpacity = 1.0;
  AtlasStructureInfo? _selectedAtlasStructure;
  List<AtlasCatalogEntry> _atlasCatalog = const <AtlasCatalogEntry>[];
  String _structureQuery = '';
  int _visibleStructureCount = 0;
  int _totalStructureCount = 0;
  int _hiddenStructureCount = 0;
  String? _isolatedStructureName;

  @override
  void initState() {
    super.initState();
    _useAtlas3d = isNativeAtlasWebViewSupported;
    _modelId =
        widget.initialModelId != null
            ? AnatomyModelId.fromValue(widget.initialModelId!)
            : AnatomyModelId.lowerLimb;
    unawaited(_ensureSeeded());
  }

  @override
  void dispose() {
    _structureSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _ensureSeeded() async {
    final existing = await ref
        .read(anatomyRepositoryProvider)
        .getLandmarksForModel(_modelId.value);
    if (existing.isEmpty) {
      await ref.read(anatomyRepositoryProvider).ensureStandardLandmarksSeeded();
    }
    if (mounted) setState(() => _seeded = true);
  }

  void _applyPreset(AnatomyCameraPreset preset) {
    if (_useAtlas3d && isNativeAtlasWebViewSupported) {
      _atlasKey.currentState?.setCameraPreset(preset);
    } else {
      setState(() => _camera = AnatomyCameraState.fromPreset(preset));
    }
  }

  Future<void> _handleCanvasTap(
    TapUpDetails details,
    Size size,
    List<AnatomicalLandmark> landmarks,
    CaseListItem caseItem,
  ) async {
    if (_placeCustomMode) {
      final Vec3 modelPos = Anatomy3dPainter.unprojectToModelPlane(
        details.localPosition,
        _camera,
        size,
      );
      final _CustomLandmarkResult? result =
          await showDialog<_CustomLandmarkResult>(
            context: context,
            builder: (BuildContext ctx) => const _CustomLandmarkDialog(),
          );
      if (result == null || !mounted) return;
      final AnatomicalLandmark saved = await ref
          .read(anatomyRepositoryProvider)
          .createCustomLandmark(
            clinicId: caseItem.clinicalCase.clinicId,
            patientId: caseItem.patient.id,
            modelId: _modelId.value,
            code: result.code,
            label: result.label,
            anatomicalRegion: caseItem.clinicalCase.anatomicalRegion,
            laterality: _sideFilter == 'all' ? 'right' : _sideFilter,
            position: modelPos,
            notes: result.notes,
          );
      if (mounted) {
        setState(() {
          _placeCustomMode = false;
          _selectedLandmarkId = saved.id;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved landmark ${saved.code} offline')),
        );
      }
      return;
    }

    // Hit-test projected landmarks
    AnatomicalLandmark? closest;
    double bestDist = 28.0;
    for (final AnatomicalLandmark lm in landmarks) {
      final Offset p = Anatomy3dPainter.project(
        Vec3(lm.posX, lm.posY, lm.posZ),
        _camera,
        size,
      );
      final double d = (p - details.localPosition).distance;
      if (d < bestDist) {
        bestDist = d;
        closest = lm;
      }
    }
    if (closest != null) {
      if (_connectStartLandmarkId != null &&
          _connectStartLandmarkId != closest.id) {
        final AnatomicalLandmark startLm = landmarks.firstWhere(
          (l) => l.id == _connectStartLandmarkId,
        );
        await ref
            .read(anatomyRepositoryProvider)
            .createAnnotation(
              caseId: caseItem.clinicalCase.id,
              modelId: _modelId.value,
              annotationType: 'line',
              landmarkId: closest.id,
              geometry: AnatomyAnnotationGeometry(
                points: <Vec3>[
                  Vec3(startLm.posX, startLm.posY, startLm.posZ),
                  Vec3(closest.posX, closest.posY, closest.posZ),
                ],
                label: '${startLm.code} → ${closest.code}',
              ),
              notes: 'Connected landmarks ${startLm.label} to ${closest.label}',
            );
        if (mounted) {
          setState(() {
            _connectStartLandmarkId = null;
            _selectedLandmarkId = closest!.id;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved 3D measurement path offline')),
          );
        }
      } else {
        setState(() => _selectedLandmarkId = closest!.id);
      }
    }
  }

  Future<void> _saveCircumferentialPlane(CaseListItem caseItem) async {
    await ref
        .read(anatomyRepositoryProvider)
        .createAnnotation(
          caseId: caseItem.clinicalCase.id,
          modelId: _modelId.value,
          annotationType: 'plane',
          geometry: AnatomyAnnotationGeometry(
            points: <Vec3>[Vec3(0, _planeY, 0)],
            planeY: _planeY,
            planeRadiusX: 0.22,
            planeRadiusZ: 0.19,
            label: 'Plane Y=${_planeY.toStringAsFixed(2)}',
            colorValue: 0xFFD97706,
          ),
          notes:
              'Visual measurement plane reference (manual tape measurement remains authoritative).',
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved circumferential plane reference')),
      );
    }
  }

  Future<void> _renameSelected(AnatomicalLandmark lm) async {
    final _CustomLandmarkResult? res = await showDialog<_CustomLandmarkResult>(
      context: context,
      builder:
          (BuildContext ctx) => _CustomLandmarkDialog(
            initialCode: lm.code,
            initialLabel: lm.label,
            initialNotes: lm.notes ?? '',
            isRename: true,
          ),
    );
    if (res == null || !mounted) return;
    await ref
        .read(anatomyRepositoryProvider)
        .renameCustomLandmark(
          landmarkId: lm.id,
          newLabel: res.label,
          newNotes: res.notes,
        );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isWide = MediaQuery.sizeOf(context).width >= 900;
    final bool isDark = theme.brightness == Brightness.dark;
    final engine = ref.watch(anatomyViewerEngineProvider);

    final AsyncValue<CaseListItem?> caseAsync = ref.watch(
      caseByIdProvider(widget.caseId),
    );
    final AsyncValue<List<AnatomicalLandmark>> landmarksAsync = ref.watch(
      modelLandmarksProvider(_modelId.value),
    );
    final AsyncValue<List<AnatomicalAnnotation>> annotationsAsync = ref.watch(
      caseAnatomyAnnotationsProvider((
        caseId: widget.caseId,
        modelId: _modelId.value,
      )),
    );

    if (!_seeded) {
      return Scaffold(
        appBar: AppBar(title: const Text('3D Anatomy Studio')),
        body: const ClinicalLoadingState(
          label: 'Preparing anatomical landmarks...',
        ),
      );
    }

    return caseAsync.when(
      loading:
          () => Scaffold(
            appBar: AppBar(title: const Text('3D Anatomy Studio')),
            body: const ClinicalLoadingState(label: 'Loading case...'),
          ),
      error:
          (Object err, _) => Scaffold(
            appBar: AppBar(title: const Text('3D Anatomy Studio')),
            body: Center(child: Text('Error: $err')),
          ),
      data: (CaseListItem? caseItem) {
        if (caseItem == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('3D Anatomy Studio')),
            body: Center(
              child: ClinicalEmptyState(
                icon: Icons.accessibility_new_rounded,
                title: 'Case not found',
                message: 'Return to cases to open the 3D Anatomy Studio.',
                actionLabel: 'Back to cases',
                onAction: () => context.go('/cases'),
              ),
            ),
          );
        }

        if (!_autoSelectedModel && widget.initialModelId == null) {
          _autoSelectedModel = true;
          String? overrideFam;
          try {
            final Object? decoded = jsonDecode(
              caseItem.clinicalCase.designJson,
            );
            if (decoded is Map<String, Object?>) {
              overrideFam = decoded['diagram_family'] as String?;
            }
          } catch (_) {
            // ignore malformed json
          }
          final DiagramFamily fam = DiagramFamily.fromCase(
            domain: caseItem.clinicalCase.domain,
            anatomicalRegion: caseItem.clinicalCase.anatomicalRegion,
            deviceName: caseItem.clinicalCase.deviceNameSnapshot,
            diagramOverride: overrideFam,
          );
          final AnatomyModelId autoModel = fam.preferred3dModel;
          final AnatomyLevelFilter autoLevel = fam.anatomyLevelFilter;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _modelId = autoModel;
                _levelFilter = autoLevel;
                if (autoModel == AnatomyModelId.spine) {
                  _showPlane = true;
                  _planeY = 0.08;
                }
              });
            }
          });
        }

        final List<AnatomicalLandmark> landmarks =
            landmarksAsync.valueOrNull ?? const <AnatomicalLandmark>[];
        final List<AnatomicalAnnotation> annotations =
            annotationsAsync.valueOrNull ?? const <AnatomicalAnnotation>[];

        AnatomicalLandmark? selectedLm;
        for (final AnatomicalLandmark lm in landmarks) {
          if (lm.id == _selectedLandmarkId) {
            selectedLm = lm;
            break;
          }
        }

        final List<RenderedLandmark> renderedLandmarks =
            landmarks
                .map(
                  (AnatomicalLandmark lm) => RenderedLandmark(
                    id: lm.id,
                    code: lm.code,
                    label: lm.label,
                    position: Vec3(lm.posX, lm.posY, lm.posZ),
                    laterality: lm.laterality,
                    isCustom: lm.isCustom,
                    isHighlighted:
                        widget.highlightLandmarkCode != null &&
                        lm.code.toUpperCase() ==
                            widget.highlightLandmarkCode!.toUpperCase(),
                    isSelected: lm.id == _selectedLandmarkId,
                  ),
                )
                .toList();

        final List<RenderedAnatomyPath> renderedPaths =
            annotations
                .where(
                  (AnatomicalAnnotation a) =>
                      a.annotationType == 'line' || a.annotationType == 'path',
                )
                .map((AnatomicalAnnotation a) {
                  final AnatomyAnnotationGeometry g =
                      AnatomyAnnotationGeometry.fromJsonString(a.geometryJson);
                  return RenderedAnatomyPath(
                    id: a.id,
                    points: g.points,
                    label: g.label,
                    colorValue: g.colorValue,
                  );
                })
                .toList();

        final Widget viewport = ClinicalCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              // Disclaimer banner required by Part 10.4
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningFor(
                    theme.brightness,
                  ).withValues(alpha: 0.10),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.warningFor(theme.brightness),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Anatomical reference only — manual physical measurement '
                        'remains authoritative unless a validated calibrated scan is attached.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.warningFor(theme.brightness),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child:
                    _useAtlas3d && isNativeAtlasWebViewSupported
                        ? Ecorche3dAtlasView(
                          key: _atlasKey,
                          isDark: isDark,
                          regionId: _modelId,
                          showBones: _showBones,
                          showCartilage: _showCartilage,
                          showSuperficialMuscles: _showSuperficialMuscles,
                          showDeepMuscles: _showDeepMuscles,
                          showLigaments: _showLigaments,
                          sideFilter: _sideFilter,
                          muscleOpacity: _muscleOpacity,
                          showPlane: _showPlane,
                          planeY: _planeY,
                          onReady: (List<AtlasCatalogEntry> catalog) {
                            if (mounted) {
                              setState(() => _atlasCatalog = catalog);
                            }
                          },
                          onStructureSelected: (AtlasStructureInfo? info) {
                            if (mounted) {
                              setState(() => _selectedAtlasStructure = info);
                            }
                          },
                          onCountsChanged: ({
                            required int visible,
                            required int total,
                            required int hiddenCount,
                            required String? isolated,
                          }) {
                            if (mounted) {
                              setState(() {
                                _visibleStructureCount = visible;
                                _totalStructureCount = total;
                                _hiddenStructureCount = hiddenCount;
                                _isolatedStructureName = isolated;
                              });
                            }
                          },
                        )
                        : LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            final Size size = Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            );
                            return GestureDetector(
                              onTapUp:
                                  (TapUpDetails d) => unawaited(
                                    _handleCanvasTap(
                                      d,
                                      size,
                                      landmarks,
                                      caseItem,
                                    ),
                                  ),
                              onPanUpdate: (DragUpdateDetails d) {
                                setState(() {
                                  _camera = _camera.copyWith(
                                    yaw: _camera.yaw + (d.delta.dx * 0.012),
                                    pitch: _camera.pitch + (d.delta.dy * 0.01),
                                  );
                                });
                              },
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  key: const ValueKey<String>(
                                    'anatomy_3d_canvas',
                                  ),
                                  size: size,
                                  painter: Anatomy3dPainter(
                                    modelId: _modelId,
                                    camera: _camera,
                                    landmarks: renderedLandmarks,
                                    paths: renderedPaths,
                                    showLandmarks: _showLandmarks,
                                    sideFilter: _sideFilter,
                                    isDark: isDark,
                                    displayMode: _displayMode,
                                    circumferencePlaneY:
                                        _showPlane ? _planeY : null,
                                    levelFilter: _levelFilter,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
              ),
              // Camera presets & controls footer
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: theme.dividerColor)),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    ...AnatomyCameraPreset.values.map(
                      (AnatomyCameraPreset preset) => ActionChip(
                        label: Text(preset.label),
                        onPressed: () => _applyPreset(preset),
                      ),
                    ),
                    if (!_useAtlas3d || !isNativeAtlasWebViewSupported)
                      ...AnatomyDisplayMode.values.map(
                        (AnatomyDisplayMode mode) => ChoiceChip(
                          label: Text(mode.label),
                          selected: _displayMode == mode,
                          onSelected: (bool sel) {
                            if (sel) setState(() => _displayMode = mode);
                          },
                        ),
                      ),
                    IconButton(
                      tooltip: 'Zoom in',
                      icon: const Icon(Icons.zoom_in_rounded, size: 20),
                      onPressed: () {
                        if (_useAtlas3d && isNativeAtlasWebViewSupported) {
                          _atlasKey.currentState?.zoomIn();
                        } else {
                          setState(
                            () =>
                                _camera = _camera.copyWith(
                                  zoom: _camera.zoom + 0.2,
                                ),
                          );
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Zoom out',
                      icon: const Icon(Icons.zoom_out_rounded, size: 20),
                      onPressed: () {
                        if (_useAtlas3d && isNativeAtlasWebViewSupported) {
                          _atlasKey.currentState?.zoomOut();
                        } else {
                          setState(
                            () =>
                                _camera = _camera.copyWith(
                                  zoom: _camera.zoom - 0.2,
                                ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        final List<AtlasCatalogEntry> filteredAtlasCatalog =
            _structureQuery.trim().isEmpty
                ? const <AtlasCatalogEntry>[]
                : _atlasCatalog
                    .where(
                      (AtlasCatalogEntry e) => e.name.toLowerCase().contains(
                        _structureQuery.trim().toLowerCase(),
                      ),
                    )
                    .take(12)
                    .toList();

        final Widget controlsPanel = SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ClinicalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (isNativeAtlasWebViewSupported) ...<Widget>[
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<bool>(
                          segments: const <ButtonSegment<bool>>[
                            ButtonSegment<bool>(
                              value: true,
                              icon: Icon(Icons.view_in_ar_rounded, size: 16),
                              label: Text('3D Atlas (664)'),
                            ),
                            ButtonSegment<bool>(
                              value: false,
                              icon: Icon(Icons.my_location_rounded, size: 16),
                              label: Text('Vector & Pins'),
                            ),
                          ],
                          selected: <bool>{_useAtlas3d},
                          onSelectionChanged:
                              (Set<bool> s) =>
                                  setState(() => _useAtlas3d = s.first),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_useAtlas3d &&
                        isNativeAtlasWebViewSupported) ...<Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Anatomical layers (tap to show / hide)',
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          if (_totalStructureCount > 0)
                            Text(
                              '$_visibleStructureCount/$_totalStructureCount',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontFeatures: AppTypography.tabularFigures,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          FilterChip(
                            label: const Text('Bones'),
                            selected: _showBones,
                            onSelected:
                                (bool v) => setState(() => _showBones = v),
                          ),
                          FilterChip(
                            label: const Text('Superficial muscles'),
                            selected: _showSuperficialMuscles,
                            onSelected:
                                (bool v) =>
                                    setState(() => _showSuperficialMuscles = v),
                          ),
                          FilterChip(
                            label: const Text('Deep muscles'),
                            selected: _showDeepMuscles,
                            onSelected:
                                (bool v) =>
                                    setState(() => _showDeepMuscles = v),
                          ),
                          FilterChip(
                            label: const Text('Cartilage'),
                            selected: _showCartilage,
                            onSelected:
                                (bool v) => setState(() => _showCartilage = v),
                          ),
                          FilterChip(
                            label: const Text('Ligaments & tendons'),
                            selected: _showLigaments,
                            onSelected:
                                (bool v) => setState(() => _showLigaments = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Text(
                            'Muscle X-Ray',
                            style: theme.textTheme.bodySmall,
                          ),
                          Expanded(
                            child: Slider(
                              min: 0.15,
                              max: 1.0,
                              value: _muscleOpacity,
                              onChanged:
                                  (double v) =>
                                      setState(() => _muscleOpacity = v),
                            ),
                          ),
                          Text(
                            '${(_muscleOpacity * 100).round()}%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFeatures: AppTypography.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                      if (_hiddenStructureCount > 0 ||
                          _isolatedStructureName != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _showBones = true;
                                _showCartilage = true;
                                _showSuperficialMuscles = true;
                                _showDeepMuscles = true;
                                _showLigaments = true;
                              });
                              _atlasKey.currentState?.showAll();
                            },
                            icon: const Icon(
                              Icons.visibility_rounded,
                              size: 16,
                            ),
                            label: Text(
                              _isolatedStructureName != null
                                  ? 'Exit isolate (show all)'
                                  : 'Show all ($_hiddenStructureCount hidden)',
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _structureSearchCtrl,
                        onChanged:
                            (String v) => setState(() => _structureQuery = v),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText:
                              'Search bone, muscle, ligament (e.g. Tibia, ACL, Achilles)',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 18,
                          ),
                          suffixIcon:
                              _structureQuery.isEmpty
                                  ? null
                                  : IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                    ),
                                    onPressed: () {
                                      _structureSearchCtrl.clear();
                                      setState(() => _structureQuery = '');
                                    },
                                  ),
                        ),
                      ),
                      if (filteredAtlasCatalog.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children:
                              filteredAtlasCatalog
                                  .map(
                                    (AtlasCatalogEntry entry) => ActionChip(
                                      label: Text(entry.name),
                                      onPressed: () {
                                        _atlasKey.currentState
                                            ?.selectStructureByName(entry.name);
                                        _structureSearchCtrl.clear();
                                        setState(() => _structureQuery = '');
                                      },
                                    ),
                                  )
                                  .toList(),
                        ),
                      ],
                      const Divider(height: 20),
                    ],
                    if (_selectedAtlasStructure != null &&
                        _useAtlas3d &&
                        isNativeAtlasWebViewSupported) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer.withValues(
                            alpha: 0.45,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.4,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _selectedAtlasStructure!.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${_selectedAtlasStructure!.tissue} • ${_selectedAtlasStructure!.side}'
                              '${_selectedAtlasStructure!.fma.isNotEmpty ? ' • ${_selectedAtlasStructure!.fma}' : ''}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: <Widget>[
                                FilledButton.tonalIcon(
                                  onPressed: () {
                                    _atlasKey.currentState?.hideSelected();
                                    setState(
                                      () => _selectedAtlasStructure = null,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.visibility_off_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Hide'),
                                ),
                                OutlinedButton.icon(
                                  onPressed:
                                      () =>
                                          _atlasKey.currentState
                                              ?.isolateSelected(),
                                  icon: const Icon(
                                    Icons.center_focus_strong_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _isolatedStructureName ==
                                            _selectedAtlasStructure!.name
                                        ? 'Show all'
                                        : 'Isolate',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      'Anatomical region',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<AnatomyModelId>(
                      isExpanded: true,
                      initialValue: _modelId,
                      decoration: const InputDecoration(
                        labelText: 'Focus 3D region',
                      ),
                      items:
                          AnatomyModelId.values
                              .map(
                                (AnatomyModelId m) =>
                                    DropdownMenuItem<AnatomyModelId>(
                                      value: m,
                                      child: Text(m.label),
                                    ),
                              )
                              .toList(),
                      onChanged: (AnatomyModelId? v) {
                        if (v != null) {
                          setState(() {
                            _modelId = v;
                            _selectedLandmarkId = null;
                            _connectStartLandmarkId = null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _useAtlas3d && isNativeAtlasWebViewSupported
                          ? 'Engine: Écorché 3D WebGL Atlas (634 meshes + 30 ligaments, offline)'
                          : 'Engine: ${engine.engineLabel}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: const <ButtonSegment<String>>[
                        ButtonSegment<String>(value: 'all', label: Text('All')),
                        ButtonSegment<String>(
                          value: 'right',
                          label: Text('Right'),
                        ),
                        ButtonSegment<String>(
                          value: 'left',
                          label: Text('Left'),
                        ),
                      ],
                      selected: <String>{_sideFilter},
                      onSelectionChanged:
                          (Set<String> s) =>
                              setState(() => _sideFilter = s.first),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show landmarks'),
                      value: _showLandmarks,
                      onChanged: (bool v) => setState(() => _showLandmarks = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Circumferential plane'),
                      value: _showPlane,
                      onChanged: (bool v) => setState(() => _showPlane = v),
                    ),
                    if (_showPlane) ...<Widget>[
                      Slider(
                        min: -0.8,
                        max: 0.8,
                        value: _planeY,
                        onChanged: (double v) => setState(() => _planeY = v),
                      ),
                      OutlinedButton.icon(
                        onPressed:
                            () =>
                                unawaited(_saveCircumferentialPlane(caseItem)),
                        icon: const Icon(Icons.save_outlined, size: 16),
                        label: const Text('Save plane annotation'),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        FilledButton.tonalIcon(
                          onPressed:
                              () => setState(
                                () => _placeCustomMode = !_placeCustomMode,
                              ),
                          icon: Icon(
                            _placeCustomMode
                                ? Icons.close_rounded
                                : Icons.add_location_alt_outlined,
                            size: 18,
                          ),
                          label: Text(
                            _placeCustomMode
                                ? 'Cancel placement'
                                : 'Place custom landmark',
                          ),
                        ),
                        if (selectedLm != null)
                          OutlinedButton.icon(
                            onPressed:
                                () => setState(
                                  () =>
                                      _connectStartLandmarkId = selectedLm!.id,
                                ),
                            icon: const Icon(Icons.timeline_rounded, size: 18),
                            label: Text(
                              _connectStartLandmarkId == selectedLm.id
                                  ? 'Tap target landmark...'
                                  : 'Connect line',
                            ),
                          ),
                      ],
                    ),
                    if (_placeCustomMode)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Tap anywhere on the 3D viewport to place a landmark in model-local coordinates.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (selectedLm != null) ...<Widget>[
                const SizedBox(height: 12),
                ClinicalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              selectedLm.label,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          Chip(label: Text(selectedLm.code)),
                        ],
                      ),
                      Text(
                        'Model coords: (${selectedLm.posX.toStringAsFixed(2)}, '
                        '${selectedLm.posY.toStringAsFixed(2)}, '
                        '${selectedLm.posZ.toStringAsFixed(2)})',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                      if (selectedLm.notes != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          selectedLm.notes!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                      if (selectedLm.isCustom) ...<Widget>[
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            TextButton.icon(
                              onPressed:
                                  () => unawaited(_renameSelected(selectedLm!)),
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Rename'),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                await ref
                                    .read(anatomyRepositoryProvider)
                                    .deleteCustomLandmark(selectedLm!.id);
                                if (mounted) {
                                  setState(() => _selectedLandmarkId = null);
                                }
                              },
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: const Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              ClinicalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Landmarks (${landmarks.length})',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    ...landmarks.map(
                      (AnatomicalLandmark lm) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        selected: lm.id == _selectedLandmarkId,
                        leading: Icon(
                          lm.isCustom
                              ? Icons.push_pin_rounded
                              : Icons.my_location_rounded,
                          size: 18,
                          color:
                              lm.isCustom
                                  ? Colors.blue
                                  : theme.colorScheme.primary,
                        ),
                        title: Text('${lm.code} • ${lm.label}'),
                        onTap:
                            () => setState(() => _selectedLandmarkId = lm.id),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ClinicalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Saved 3D annotations (${annotations.length})',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    if (annotations.isEmpty)
                      Text(
                        'No 3D annotations saved for this case and model yet.',
                        style: theme.textTheme.bodySmall,
                      )
                    else
                      ...annotations.map(
                        (AnatomicalAnnotation a) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            a.notes ?? a.annotationType.toUpperCase(),
                          ),
                          subtitle: Text(a.annotationType),
                          trailing: IconButton(
                            tooltip: 'Delete annotation',
                            icon: const Icon(Icons.delete_outline, size: 18),
                            onPressed:
                                () => unawaited(
                                  ref
                                      .read(anatomyRepositoryProvider)
                                      .deleteAnnotation(a.id),
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('3D Anatomy Studio'),
                Text(
                  '${caseItem.patient.fullName} • ${caseItem.clinicalCase.jobNumber}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            leading: IconButton(
              tooltip: 'Back to case',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.go('/cases/${widget.caseId}'),
            ),
          ),
          body: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child:
                  isWide
                      ? Row(
                        children: <Widget>[
                          Expanded(flex: 3, child: viewport),
                          const SizedBox(width: 12),
                          Expanded(flex: 2, child: controlsPanel),
                        ],
                      )
                      : Column(
                        children: <Widget>[
                          Expanded(flex: 5, child: viewport),
                          const SizedBox(height: 12),
                          Expanded(flex: 4, child: controlsPanel),
                        ],
                      ),
            ),
          ),
        );
      },
    );
  }
}

class _CustomLandmarkResult {
  const _CustomLandmarkResult({
    required this.code,
    required this.label,
    required this.notes,
  });

  final String code;
  final String label;
  final String notes;
}

class _CustomLandmarkDialog extends StatefulWidget {
  const _CustomLandmarkDialog({
    this.initialCode = '',
    this.initialLabel = '',
    this.initialNotes = '',
    this.isRename = false,
  });

  final String initialCode;
  final String initialLabel;
  final String initialNotes;
  final bool isRename;

  @override
  State<_CustomLandmarkDialog> createState() => _CustomLandmarkDialogState();
}

class _CustomLandmarkDialogState extends State<_CustomLandmarkDialog> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _labelCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.initialCode);
    _labelCtrl = TextEditingController(text: widget.initialLabel);
    _notesCtrl = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _labelCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isRename ? 'Rename custom landmark' : 'Place custom landmark',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (!widget.isRename) ...<Widget>[
              TextField(
                controller: _codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Landmark code',
                  hintText: 'e.g. SCAR_PROX',
                ),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _labelCtrl,
              decoration: const InputDecoration(
                labelText: 'Landmark label',
                hintText: 'e.g. Sensitive scar margin',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final String code =
                widget.isRename
                    ? widget.initialCode
                    : _codeCtrl.text.trim().toUpperCase();
            final String label = _labelCtrl.text.trim();
            if (code.isEmpty || label.isEmpty) return;
            Navigator.of(context).pop(
              _CustomLandmarkResult(
                code: code,
                label: label,
                notes: _notesCtrl.text.trim(),
              ),
            );
          },
          child: Text(widget.isRename ? 'Save' : 'Place landmark'),
        ),
      ],
    );
  }
}
