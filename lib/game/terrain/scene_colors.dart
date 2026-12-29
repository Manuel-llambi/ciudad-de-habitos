import 'dart:ui';

/// Scene color tokens from `context/design-system.md` (Escena).
///
/// Scene only: the UI has its own tokens in `lib/ui/`.
abstract final class SceneColors {
  // Ground and background.
  static const mapBackground = Color(0xFFFFF1DD);
  static const mapEdgeLight = Color(0xFFE3C9A3);
  static const mapEdgeShadow = Color(0xFFCDAE86);
  static const grassLight = Color(0xFFB7DA9A);
  static const grassDark = Color(0xFFAED493);
  static const grassTuft = Color(0xFF8FC074);
  static const cloud = Color(0xFFFFF8EE);
  static const lotGrass = Color(0xFFC5E3A6);
  static const lotGrassStripe = Color(0xFFBBDC9B);
  static const plotSideLight = Color(0xFFF6E3C3);
  static const plotSideShadow = Color(0xFFE3C9A0);

  // Building works: soil, pit and fence (design-system, Escena).
  static const soil = Color(0xFFE6CDA4);
  static const soilStripe = Color(0xFFDEC297);
  static const soilDark = Color(0xFFC9A06C);
  static const pit = Color(0xFFA57C54);
  static const pitWallLight = Color(0xFFB98F5F);
  static const pitWallShadow = Color(0xFF9E7647);

  /// Shadow face of the fence; its light face is [cream].
  static const fenceShadow = Color(0xFFEBD9BE);

  /// Shadow face of the fence cap; its light face is [orange].
  static const fenceCapShadow = Color(0xFFD9701A);

  // Concrete (slab and floors): light left face, middle top, shadow right.
  static const concreteLight = Color(0xFFE9DFD0);
  static const concrete = Color(0xFFD3C9BA);
  static const concreteShadow = Color(0xFFB9AF9F);

  /// Reinforcement bars of the foundations.
  static const rebar = Color(0xFFB65A2A);

  // Steel (columns, beams and the truck bed).
  static const steelLight = Color(0xFFB7C2CA);
  static const steel = Color(0xFF9AA7B1);
  static const steelShadow = Color(0xFF7F8E9A);

  // Walls (peach) with floor lines, plinth and open window holes.
  static const wallLight = Color(0xFFFFE3C7);
  static const wallShadow = Color(0xFFF0C195);
  static const wallLineLight = Color(0xFFF1D0AC);
  static const wallLineShadow = Color(0xFFDDAD7E);
  static const plinthLight = Color(0xFFE8A66A);
  static const plinthShadow = Color(0xFFD18C52);
  static const windowOpenLight = Color(0xFF5A4638);
  static const windowOpenShadow = Color(0xFF4A382C);

  /// Scaffold: planks are [orange] with this edge; poles and braces in
  /// [scaffoldPole] (`neutral.700`).
  static const scaffoldPlankShadow = Color(0xFFC8630F);
  static const scaffoldPole = Color(0xFF7A6F63);

  // Glass: the light frame is [cream].
  static const glassLight = Color(0xFF8EC5D6);
  static const glassShadow = Color(0xFF7BB0C2);
  static const glassFrameShadow = Color(0xFFF6E6CF);
  static const glassReflection = Color(0xFFC9E7EF);

  // Roof: the light slope is [orange].
  static const roofShadow = fenceCapShadow;
  static const roofEdge = scaffoldPlankShadow;

  /// Rows of tiles, #E9741A at 45 %.
  static const roofTileRow = Color(0x73E9741A);
  static const roofRidge = Color(0xFFE2691A);

  // Finished building: chimney (rim in [cream]), door, awning (light
  // stripes in [orange] and [cream]), flag (cloth [orange], star [cream])
  // and street lamps (globe in [yellow]).
  static const chimneyLight = Color(0xFFC8693A);
  static const chimneyShadow = Color(0xFFA85430);
  static const chimneyCap = Color(0xFF8E4527);
  static const door = Color(0xFF4A3326);
  static const awningOrangeShadow = fenceCapShadow;
  static const awningCreamShadow = fenceShadow;
  static const flagPole = Color(0xFF2B2520);
  static const lampPost = Color(0xFF2B231D);

  /// #FFD45E at 40 % around the lamp globe.
  static const lampHalo = Color(0x66FFD45E);

  // Crane: the middle tone is [yellow] (`yellow.300`).
  static const craneLight = Color(0xFFFFD45E);
  static const crane = yellow;
  static const craneShadow = Color(0xFFE0A820);
  static const counterweightLight = Color(0xFF8A7F73);
  static const counterweightShadow = Color(0xFF554C43);

  // Worker: the helmet reuses the crane tones, the vest light is [orange]
  // with a [cream] stripe (its shadow half shares the fence shadow), the
  // pants are `neutral.700` like the scaffold poles and the eyes are
  // [workerPantsShadow]. The hammer uses the dark soil (handle) and steel
  // (head) tones; the floor shadow is the [contactShadow] and the sparkle
  // is [yellow]. [workerInk] is only for the old `paintWorker` of
  // `workers_component.dart` and goes away with it.
  static const workerHelmetLight = craneLight;
  static const workerHelmet = crane;
  static const workerHelmetShadow = craneShadow;
  static const workerVestShadow = fenceCapShadow;
  static const workerStripeShadow = fenceShadow;
  static const workerSkinLight = Color(0xFFF0B98D);
  static const workerSkinShadow = Color(0xFFD99A6C);
  static const workerPants = scaffoldPole;
  static const workerPantsShadow = Color(0xFF5E554B);
  static const workerHammerHandle = soilDark;
  static const workerHammerHead = steel;
  static const workerHammerHeadShadow = steelShadow;
  static const workerShadow = contactShadow;
  static const workerSparkle = yellow;
  static const workerInk = lampPost;

  // Dump truck: orange cab with glass windows, a steel bed and wheels in
  // the worker pants tones with a [cream] rim.
  static const truckCab = orange;
  static const truckCabShadow = fenceCapShadow;
  static const truckGlass = glassLight;
  static const truckGlassShadow = glassShadow;
  static const truckBedLight = steelLight;
  static const truckBed = steel;
  static const truckBedShadow = steelShadow;
  static const truckWheel = workerPants;
  static const truckWheelShadow = workerPantsShadow;
  static const truckRim = cream;

  // Dust cloud: two light and two shadow tones, shared with the fence and
  // the soil.
  static const dustLight = cream;
  static const dustLightAlt = fenceShadow;
  static const dustShadow = soilStripe;
  static const dustShadowAlt = soil;

  // Confetti of the inauguration.
  static const confettiOrange = orange;
  static const confettiYellow = yellow;
  static const confettiGreen = plotValid;
  static const confettiRed = coral;
  static const confettiBlue = Color(0xFF4F8FB0);
  static const confettiColors = [
    confettiOrange,
    confettiYellow,
    confettiGreen,
    confettiRed,
    confettiBlue,
  ];

  // Vegetation, rock and flowers.
  static const treeLight = Color(0xFF7CC672);
  static const tree = Color(0xFF5FAE5C);
  static const treeShadow = Color(0xFF3F8C4A);
  static const pine = Color(0xFF4C9F78);
  static const pineLight = Color(0xFF6DBB93);
  static const pineShadow = Color(0xFF357C5B);
  static const cherry = Color(0xFFFFB48A);
  static const cherryLight = Color(0xFFFFD2B5);
  static const cherryShadow = Color(0xFFF08F66);
  static const trunk = Color(0xFF8A5A3B);
  static const trunkShadow = Color(0xFF6E4630);
  static const rock = Color(0xFFB5AA9C);
  static const rockLight = Color(0xFFCFC5B8);
  static const rockHighlight = Color(0xFFE3DACD);
  static const orange = Color(0xFFFF8A2B);
  static const yellow = Color(0xFFFFC83D);
  static const coral = Color(0xFFD6452F);
  static const cream = Color(0xFFFFF8EE);

  // Ghost plot. plotInvalid repeats coral on purpose: same value, other use.
  static const plotValid = Color(0xFF2A7F47);
  static const plotInvalid = Color(0xFFD6452F);

  /// Soft contact shadow under loose elements: ink at 13 % opacity.
  static const contactShadow = Color(0x212B2520);
}
