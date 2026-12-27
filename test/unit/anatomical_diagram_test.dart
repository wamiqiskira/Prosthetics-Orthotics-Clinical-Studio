import 'package:flutter_test/flutter_test.dart';
import 'package:po_clinical_studio/features/measurements/domain/anatomical_diagram_models.dart';
import 'package:po_clinical_studio/features/measurements/presentation/anatomical_diagram_painter.dart';

void main() {
  test(
    'DiagramFamily auto-resolves accurately across all 31 P&O device models',
    () {
      expect(DiagramFamily.values.length, 31);

      // Lower Limb Prosthetics
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Hip disarticulation',
        ),
        DiagramFamily.hipDisarticulationProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Transfemoral / AK prosthesis',
        ),
        DiagramFamily.akProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Knee disarticulation',
        ),
        DiagramFamily.kdProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Transtibial / BK prosthesis',
        ),
        DiagramFamily.bkProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Symes',
        ),
        DiagramFamily.symesProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Partial foot',
        ),
        DiagramFamily.partialFootProsthetic,
      );

      // Upper Limb Prosthetics
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Shoulder disarticulation',
        ),
        DiagramFamily.shoulderDisarticulationProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Transhumeral / Above elbow (AE)',
        ),
        DiagramFamily.aeProsthetic,
      );
      expect(DiagramFamily.aeProsthetic.isHumeralOnly, isTrue);
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Elbow disarticulation',
        ),
        DiagramFamily.edProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Transradial / Below elbow',
        ),
        DiagramFamily.beProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Wrist disarticulation',
        ),
        DiagramFamily.wdProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Partial hand',
        ),
        DiagramFamily.partialHandProsthetic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'prosthetics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Finger prosthesis',
        ),
        DiagramFamily.fingerThumbProsthetic,
      );

      // Lower Limb Orthotics
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'HKAFO / RGO',
        ),
        DiagramFamily.hkafoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Locked KAFO',
        ),
        DiagramFamily.kafoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Caliper (Ischial-bearing)',
        ),
        DiagramFamily.caliperOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Hinged Knee Brace (KO)',
        ),
        DiagramFamily.koOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Solid AFO',
        ),
        DiagramFamily.afoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'SMO',
        ),
        DiagramFamily.smoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'UCBL',
        ),
        DiagramFamily.foInsoleOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'CTEV Boots & Bar (Denis Browne)',
        ),
        DiagramFamily.ctevBootsBarOrthotic,
      );

      // Upper Limb Orthotics
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'SEWHO (Shoulder-elbow-wrist-hand)',
        ),
        DiagramFamily.soSewhoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Humeral orthosis (HO / Sarmiento)',
        ),
        DiagramFamily.humeralOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'EWHO (Elbow-wrist-hand orthosis)',
        ),
        DiagramFamily.eoEwhoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'WHO Wrist cock-up splint',
        ),
        DiagramFamily.whoWoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'upper_limb',
          deviceName: 'Thumb spica',
        ),
        DiagramFamily.handFingerOrthotic,
      );

      // Spinal Orthotics
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'spine_trunk',
          deviceName: 'Philadelphia collar',
        ),
        DiagramFamily.cervicalOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'spine_trunk',
          deviceName: 'CTO',
        ),
        DiagramFamily.ctoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'spine_trunk',
          deviceName: 'TLSO Boston Brace',
        ),
        DiagramFamily.spinalOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'spine_trunk',
          deviceName: 'SIO (Sacroiliac orthosis)',
        ),
        DiagramFamily.lsoSioOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'spine_trunk',
          deviceName: 'Halo-Vest orthosis',
        ),
        DiagramFamily.haloVestOrthotic,
      );

      // Legacy alias compatibility & custom override priority
      expect(
        DiagramFamily.fromValue('upper_limb_prosthetic'),
        DiagramFamily.beProsthetic,
      );
      expect(
        DiagramFamily.fromValue('upper_limb_orthotic'),
        DiagramFamily.whoWoOrthotic,
      );
      expect(
        DiagramFamily.fromCase(
          domain: 'orthotics',
          anatomicalRegion: 'lower_limb',
          deviceName: 'Custom exotic brace',
          diagramOverride: DiagramFamily.ctevBootsBarOrthotic.value,
        ),
        DiagramFamily.ctevBootsBarOrthotic,
      );
    },
  );

  test(
    'orthotic stations use named clinical landmarks while prosthetic stations use step offsets',
    () {
      final afo = buildCircumferenceStations(
        family: DiagramFamily.afoOrthotic,
        step: StationStepPreset.oneInch,
        count: 7,
      );
      expect(afo.first.offsetLabel, '2cm < Fib head');
      expect(afo[4].offsetLabel, 'Across malleoli');
      expect(afo.last.offsetLabel, 'Forefoot (MTH)');
      expect(DiagramFamily.afoOrthotic.isOrthotic, isTrue);
      expect(DiagramFamily.spinalOrthotic.isTransverseSpinal, isTrue);
      expect(DiagramFamily.bkProsthetic.isOrthotic, isFalse);

      final kafo = buildCircumferenceStations(
        family: DiagramFamily.kafoOrthotic,
        step: StationStepPreset.oneInch,
        count: 7,
      );
      expect(kafo.first.offsetLabel, 'Ischial / Prox thigh');
      expect(
        DiagramFamily.kafoOrthotic.diameterSpecs.map((d) => d.label),
        contains('Across ischial tuberosity ML'),
      );
    },
  );

  test(
    'generates evenly spaced 1-inch, 2 cm, and 2.5 cm circumferential stations',
    () {
      final oneInch = buildCircumferenceStations(
        family: DiagramFamily.bkProsthetic,
        step: StationStepPreset.oneInch,
        count: 7,
      );
      expect(oneInch.length, 7);
      expect(oneInch.first.offsetLabel, '0"');
      expect(oneInch[1].offsetLabel, '1"');
      expect(oneInch.last.offsetLabel, '6"');
      expect(oneInch.first.normalizedX, greaterThan(oneInch.last.normalizedX));

      final twoCm = buildCircumferenceStations(
        family: DiagramFamily.bkProsthetic,
        step: StationStepPreset.twoCm,
        count: 5,
      );
      expect(twoCm.length, 5);
      expect(twoCm[2].offsetLabel, '4 cm');

      // Clamps safely between 4 and 12 stations
      expect(
        buildCircumferenceStations(
          family: DiagramFamily.akProsthetic,
          step: StationStepPreset.oneInch,
          count: 20,
        ).length,
        12,
      );
      expect(
        buildCircumferenceStations(
          family: DiagramFamily.akProsthetic,
          step: StationStepPreset.oneInch,
          count: 2,
        ).length,
        4,
      );
    },
  );

  test(
    'ClinicalSketchDoc round-trips strokes, arrows, and label pins cleanly',
    () {
      const ClinicalSketchDoc doc = ClinicalSketchDoc(
        template: SketchBackgroundTemplate.bkLimb,
        strokes: <SketchStroke>[
          SketchStroke(
            id: 's1',
            tool: 'dimension_line',
            colorValue: 0xFF0F766E,
            strokeWidth: 2.5,
            points: <List<double>>[
              <double>[0.1, 0.2],
              <double>[0.8, 0.2],
            ],
          ),
          SketchStroke(
            id: 's2',
            tool: 'label_pin',
            colorValue: 0xFFDC2626,
            strokeWidth: 2.0,
            points: <List<double>>[
              <double>[0.4, 0.5],
            ],
            text: 'Tender fib head',
          ),
        ],
      );
      final ClinicalSketchDoc decoded = ClinicalSketchDoc.fromJsonString(
        doc.toJsonString(),
      );
      expect(decoded.template, SketchBackgroundTemplate.bkLimb);
      expect(decoded.strokes.length, 2);
      expect(decoded.strokes.last.text, 'Tender fib head');
    },
  );

  test(
    'screenXFraction mirrors stations symmetrically for left vs right side',
    () {
      final stations = buildCircumferenceStations(
        family: DiagramFamily.bkProsthetic,
        step: StationStepPreset.oneInch,
        count: 7,
      );
      for (final st in stations) {
        final double rightX = AnatomicalCircumferentialPainter.screenXFraction(
          st,
          isLeftSide: false,
        );
        final double leftX = AnatomicalCircumferentialPainter.screenXFraction(
          st,
          isLeftSide: true,
        );
        expect(rightX + leftX, closeTo(1.0, 1e-9));
        expect(rightX, inInclusiveRange(0.05, 0.95));
        expect(leftX, inInclusiveRange(0.05, 0.95));
      }
    },
  );

  test(
    'ClinicalSketchDoc round-trips multi-sheet clinic notebook and preserves legacy JSON compatibility',
    () {
      const ClinicalSketchDoc notebook = ClinicalSketchDoc(
        template: SketchBackgroundTemplate.bkLimb,
        strokes: <SketchStroke>[
          SketchStroke(
            id: 'c1',
            tool: 'circumference_ring',
            colorValue: 0xFF0F766E,
            strokeWidth: 2.0,
            points: <List<double>>[
              <double>[0.2, 0.3],
              <double>[0.4, 0.7],
            ],
          ),
        ],
        sheets: <ClinicalSketchSheet>[
          ClinicalSketchSheet(
            sheetId: 'circumference',
            label: 'Circumference',
            template: SketchBackgroundTemplate.bkLimb,
            strokes: <SketchStroke>[
              SketchStroke(
                id: 'c1',
                tool: 'circumference_ring',
                colorValue: 0xFF0F766E,
                strokeWidth: 2.0,
                points: <List<double>>[
                  <double>[0.2, 0.3],
                  <double>[0.4, 0.7],
                ],
              ),
            ],
          ),
          ClinicalSketchSheet(
            sheetId: 'longitudinal',
            label: 'Longitudinal',
            template: SketchBackgroundTemplate.lowerLimbBilateral,
            strokes: <SketchStroke>[
              SketchStroke(
                id: 'l1',
                tool: 'dimension_line',
                colorValue: 0xFF0F172A,
                strokeWidth: 2.5,
                points: <List<double>>[
                  <double>[0.2, 0.1],
                  <double>[0.2, 0.9],
                ],
              ),
            ],
          ),
          ClinicalSketchSheet(
            sheetId: 'sound_side',
            label: 'Sound side',
            template: SketchBackgroundTemplate.lowerLimbBilateral,
            strokes: <SketchStroke>[
              SketchStroke(
                id: 's1',
                tool: 'label_pin',
                colorValue: 0xFFDC2626,
                strokeWidth: 2.0,
                points: <List<double>>[
                  <double>[0.5, 0.5],
                ],
                text: 'Sound 34 in',
              ),
            ],
          ),
          ClinicalSketchSheet(
            sheetId: 'free_socket',
            label: 'Free / socket',
            template: SketchBackgroundTemplate.blank,
            strokes: <SketchStroke>[],
          ),
        ],
      );

      final ClinicalSketchDoc decoded = ClinicalSketchDoc.fromJsonString(
        notebook.toJsonString(),
      );
      expect(decoded.totalMarkCount, 3);
      expect(decoded.nonEmptySheets.length, 3);
      expect(decoded.sheetFor(SketchSheetTab.longitudinal).strokes.length, 1);
      expect(
        decoded.sheetFor(SketchSheetTab.soundSide).strokes.first.text,
        'Sound 34 in',
      );
      expect(decoded.sheetFor(SketchSheetTab.freeSocket).strokes, isEmpty);

      // Legacy single-sheet JSON compatibility
      final ClinicalSketchDoc legacy = ClinicalSketchDoc.fromJsonString(
        '{"template":"bk_limb","strokes":[{"id":"x","tool":"pen","colorValue":4279179050,"strokeWidth":2.0,"points":[[0.1,0.1],[0.2,0.2]]}]}',
      );
      expect(legacy.totalMarkCount, 1);
      expect(legacy.nonEmptySheets.length, 1);
      expect(legacy.sheetFor(SketchSheetTab.circumference).strokes.length, 1);
    },
  );
}
