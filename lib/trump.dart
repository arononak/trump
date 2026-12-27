import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'src/trump_speech_overlay.dart';

enum TrumpTriggerMode { randomInterval, shake }

const List<String> _trumpArtAssets = [
  'assets/1.png',
  'assets/2.png',
  'assets/3.png',
  'assets/4.png',
  'assets/5.png',
];

class TrumpQuote {
  const TrumpQuote({required this.english, required this.polish});

  final String english;
  final String polish;

  String forLocale(Locale locale) =>
      locale.languageCode == 'pl' ? polish : english;
}

const List<TrumpQuote> trumpQuotes = [
  TrumpQuote(
    english:
        'In Springfield, Ohio, the newcomers are supposedly dining on the local dogs, cats, and household pets—it is happening all over our country!',
    polish:
        'W Springfield w stanie Ohio przybysze podobno jedzą lokalne psy, koty i inne zwierzęta domowe — i dzieje się to w całym naszym kraju!',
  ),
  TrumpQuote(
    english:
        "She has a very low IQ. Everybody knows it, I hate to say it, very low!",
    polish:
        'Ona ma bardzo niskie IQ. Wszyscy to wiedzą, nie lubię tego mówić, bardzo niskie!',
  ),
  TrumpQuote(
    english: 'Despite the constant negative press covfefe.',
    polish: 'Mimo ciągłej negatywnej prasy covfefe.',
  ),
  TrumpQuote(
    english: "I'm a very stable genius.",
    polish: 'Jestem bardzo stabilnym geniuszem.',
  ),
  TrumpQuote(
    english:
        "I don't understand wind. I know windmills very much. They drive the whales crazy.",
    polish:
        'Nie rozumiem wiatru. Bardzo dobrze znam wiatraki. Doprowadzają wieloryby do szaleństwa.',
  ),
  TrumpQuote(
    english: "I have never seen a thin person drinking Diet Coke.",
    polish: 'Nigdy nie widziałem szczupłej osoby pijącej dietetyczną colę.',
  ),
  TrumpQuote(
    english: "I know words. I have the best words.",
    polish: 'Znam słowa. Mam najlepsze słowa.',
  ),
  TrumpQuote(
    english: "Could we hit the hurricane with a nuke? I'm just asking!",
    polish: 'Czy możemy zrzucić bombę atomową na huragan? Tylko pytam!',
  ),
  TrumpQuote(
    english:
        "If you look at the bleach, it knocks the virus out in a minute. One minute!",
    polish: 'Spójrzcie na wybielacz, niszczy wirusa w minutę. Jedną minutę!',
  ),
  TrumpQuote(
    english:
        "I think I am actually humble. I'm much more humble than you would understand.",
    polish:
        'Myślę, że właściwie jestem skromny. Jestem o wiele skromniejszy, niż moglibyście pojąć.',
  ),
  TrumpQuote(
    english:
        "You have to flush the toilet 10 times, 15 times, as opposed to once!",
    polish: 'Trzeba spuszczać wodę w toalecie 10 razy, 15 razy, zamiast raz!',
  ),
  TrumpQuote(
    english: "I love the poorly educated.",
    polish: 'Kocham słabo wykształconych.',
  ),
  TrumpQuote(
    english:
        "We're going to build a great wall, and Mexico is going to pay for it.",
    polish: 'Zbudujemy wielki mur i zapłaci za niego Meksyk.',
  ),
  TrumpQuote(
    english: "I know more about ISIS than the generals do, believe me.",
    polish: 'Wiem o ISIS więcej niż generałowie, uwierzcie mi.',
  ),
  TrumpQuote(
    english:
        "My fingers are long and beautiful, as are various other parts of my body.",
    polish:
        'Moje palce są długie i piękne, podobnie jak różne inne części mojego ciała.',
  ),
  TrumpQuote(
    english: "Nobody has more respect for women than I do. Nobody!",
    polish: 'Nikt nie szanuje kobiet bardziej niż ja. Nikt!',
  ),
  TrumpQuote(
    english:
        "The concept of global warming was created by and for the Chinese.",
    polish:
        'Koncepcję globalnego ocieplenia stworzyli Chińczycy i dla Chińczyków.',
  ),
  TrumpQuote(
    english:
        "I could stand in the middle of Fifth Avenue and shoot somebody, and I wouldn't lose voters.",
    polish:
        'Mógłbym stanąć na środku Piątej Alei i do kogoś strzelić, a i tak nie straciłbym wyborców.',
  ),
  TrumpQuote(
    english: "We will have so much winning you may get bored with winning.",
    polish: 'Będziemy tyle wygrywać, że możecie się tym znudzić.',
  ),
  TrumpQuote(
    english: "I have a very good brain and I've said a lot of things.",
    polish: 'Mam bardzo dobry mózg i powiedziałem wiele rzeczy.',
  ),
];

class TrumpAddon extends NavigatorObserver {
  TrumpAddon({
    this.enabled = kDebugMode,
    TrumpTriggerMode triggerMode = TrumpTriggerMode.randomInterval,
    int initialDelaySeconds = 5,
    int showDurationSeconds = 8,
    int minRandomIntervalSeconds = 10,
    int maxRandomIntervalSeconds = 60,
    double shakeThreshold = 18,
    math.Random? random,
  }) : assert(shakeThreshold > 0),
       assert(initialDelaySeconds >= 0),
       assert(showDurationSeconds > 0),
       assert(minRandomIntervalSeconds >= 10),
       assert(maxRandomIntervalSeconds <= 60),
       assert(maxRandomIntervalSeconds >= minRandomIntervalSeconds),
       _triggerMode = triggerMode,
       _initialDelaySeconds = initialDelaySeconds,
       _showDurationSeconds = showDurationSeconds,
       _minRandomIntervalSeconds = minRandomIntervalSeconds,
       _maxRandomIntervalSeconds = maxRandomIntervalSeconds,
       _shakeThreshold = shakeThreshold,
       _random = random ?? math.Random();

  final bool enabled;

  bool get isEnabled => enabled && kDebugMode;

  TrumpTriggerMode _triggerMode;
  final int _initialDelaySeconds;
  final int _showDurationSeconds;
  int _minRandomIntervalSeconds;
  int _maxRandomIntervalSeconds;
  final double _shakeThreshold;
  final math.Random _random;

  TrumpTriggerMode get triggerMode => _triggerMode;
  int get initialDelaySeconds => _initialDelaySeconds;
  int get showDurationSeconds => _showDurationSeconds;
  int get minRandomIntervalSeconds => _minRandomIntervalSeconds;
  int get maxRandomIntervalSeconds => _maxRandomIntervalSeconds;
  double get shakeThreshold => _shakeThreshold;

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  Timer? _triggerTimer;
  Timer? _hideTimer;
  Timer? _removeOverlayTimer;
  OverlayState? _overlayState;
  OverlayEntry? _overlayEntry;
  TrumpQuote? _currentQuote;
  String? _currentArtAsset;
  Offset _currentPosition = Offset.zero;
  int _previousQuoteIndex = -1;
  int _previousArtIndex = -1;
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);
  bool _isVisible = false;
  bool _hasStarted = false;
  bool _isWaitingForOverlay = false;
  bool _isDisposed = false;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (!isEnabled || _hasStarted || _isDisposed) {
      return;
    }

    final navigator = route.navigator;
    if (navigator == null) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: StateError('The route is not attached to a navigator.'),
          library: 'trump',
          context: ErrorDescription(
            'while attaching the Trump addon to its navigator',
          ),
        ),
      );
      return;
    }
    _attachToNavigator(navigator);
  }

  void _attachToNavigator(NavigatorState navigator) {
    if (_hasStarted || _isDisposed) {
      return;
    }
    if (navigator.overlay == null) {
      if (_isWaitingForOverlay) {
        return;
      }
      _isWaitingForOverlay = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _isWaitingForOverlay = false;
        if (_hasStarted || _isDisposed) {
          return;
        }
        _initializeNavigator(navigator);
      });
      return;
    }

    _initializeNavigator(navigator);
  }

  void _initializeNavigator(NavigatorState navigator) {
    _overlayState = navigator.overlay;
    if (_overlayState == null) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: StateError('The navigator overlay is unavailable.'),
          library: 'trump',
          context: ErrorDescription(
            'while attaching the Trump addon to its navigator',
          ),
        ),
      );
      return;
    }

    _hasStarted = true;
    _startTrigger();
  }

  void updateSettings({
    TrumpTriggerMode? triggerMode,
    int? minRandomIntervalSeconds,
    int? maxRandomIntervalSeconds,
  }) {
    if (_isDisposed) {
      throw StateError('Cannot update a disposed TrumpAddon.');
    }

    final nextMin = minRandomIntervalSeconds ?? _minRandomIntervalSeconds;
    final nextMax = maxRandomIntervalSeconds ?? _maxRandomIntervalSeconds;
    if (nextMin < 10 || nextMin > 60) {
      throw ArgumentError.value(
        nextMin,
        'minRandomIntervalSeconds',
        'Must be between 10 and 60.',
      );
    }
    if (nextMax < 10 || nextMax > 60) {
      throw ArgumentError.value(
        nextMax,
        'maxRandomIntervalSeconds',
        'Must be between 10 and 60.',
      );
    }
    if (nextMax < nextMin) {
      throw ArgumentError.value(
        nextMax,
        'maxRandomIntervalSeconds',
        'Must be greater than or equal to minRandomIntervalSeconds.',
      );
    }

    _triggerMode = triggerMode ?? _triggerMode;
    _minRandomIntervalSeconds = nextMin;
    _maxRandomIntervalSeconds = nextMax;
    _restartTrigger();
  }

  void _startTrigger() {
    if (triggerMode == TrumpTriggerMode.randomInterval) {
      _triggerTimer = Timer(
        Duration(seconds: initialDelaySeconds),
        _showOverlay,
      );
      return;
    }

    _accelerometerSubscription =
        accelerometerEventStream(
          samplingPeriod: const Duration(milliseconds: 100),
        ).listen(
          _handleAccelerometerEvent,
          onError: (Object error, StackTrace stackTrace) {
            FlutterError.reportError(
              FlutterErrorDetails(
                exception: error,
                stack: stackTrace,
                library: 'trump',
                context: ErrorDescription(
                  'while listening to shake events for the Trump addon',
                ),
              ),
            );
          },
        );
  }

  void _restartTrigger() {
    _triggerTimer?.cancel();
    _accelerometerSubscription?.cancel();
    if (_hasStarted && !_isDisposed) {
      _startTrigger();
    }
  }

  void _scheduleRandomTrigger() {
    if (_isDisposed || triggerMode != TrumpTriggerMode.randomInterval) {
      return;
    }

    final seconds =
        minRandomIntervalSeconds +
        _random.nextInt(
          maxRandomIntervalSeconds - minRandomIntervalSeconds + 1,
        );
    _triggerTimer = Timer(Duration(seconds: seconds), _showOverlay);
  }

  void _showOverlay() {
    if (!isEnabled || _isDisposed || _overlayState == null) {
      return;
    }

    _removeOverlayTimer?.cancel();
    final quoteIndex = _random.nextInt(trumpQuotes.length);
    final artIndex = _random.nextInt(_trumpArtAssets.length);
    _previousQuoteIndex = _differentIndex(
      quoteIndex,
      _previousQuoteIndex,
      trumpQuotes.length,
    );
    _previousArtIndex = _differentIndex(
      artIndex,
      _previousArtIndex,
      _trumpArtAssets.length,
    );
    _currentQuote = trumpQuotes[_previousQuoteIndex];
    _currentArtAsset = _trumpArtAssets[_previousArtIndex];
    _currentPosition = Offset(_random.nextDouble(), _random.nextDouble());
    _isVisible = true;
    _overlayEntry ??= OverlayEntry(builder: _buildOverlay);
    if (_overlayEntry!.mounted) {
      _overlayEntry!.markNeedsBuild();
    } else {
      _overlayState!.insert(_overlayEntry!);
    }
    _hideTimer?.cancel();
    _hideTimer = Timer(Duration(seconds: showDurationSeconds), _hideOverlay);
  }

  int _differentIndex(int candidate, int previous, int length) {
    if (length < 2 || candidate != previous) {
      return candidate;
    }
    return (candidate + 1) % length;
  }

  Widget _buildOverlay(BuildContext context) {
    if (!_isVisible || _currentQuote == null || _currentArtAsset == null) {
      return const SizedBox.shrink();
    }

    return TrumpSpeechOverlay(
      key: ValueKey((_previousQuoteIndex, _previousArtIndex)),
      quote: _currentQuote!.forLocale(Localizations.localeOf(context)),
      artAsset: _currentArtAsset!,
      normalizedPosition: _currentPosition,
      visible: _isVisible,
      onDismiss: _hideOverlay,
    );
  }

  void _hideOverlay() {
    if (_isDisposed || !_isVisible) {
      return;
    }
    _hideTimer?.cancel();
    _isVisible = false;
    _overlayEntry?.markNeedsBuild();
    _removeOverlayTimer?.cancel();
    _removeOverlayTimer = Timer(
      TrumpSpeechOverlay.exitDuration,
      _removeOverlay,
    );
    _scheduleRandomTrigger();
  }

  void _removeOverlay() {
    _removeOverlayTimer = null;
    final entry = _overlayEntry;
    if (entry == null) {
      return;
    }
    if (entry.mounted) {
      entry.remove();
    }
    entry.dispose();
    _overlayEntry = null;
  }

  void dispose() {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    _triggerTimer?.cancel();
    _hideTimer?.cancel();
    _removeOverlayTimer?.cancel();
    _accelerometerSubscription?.cancel();
    _overlayEntry?.remove();
    _overlayEntry?.dispose();
    _overlayEntry = null;
  }

  void _handleAccelerometerEvent(AccelerometerEvent event) {
    final magnitude = math.sqrt(
      event.x * event.x + event.y * event.y + event.z * event.z,
    );
    final now = DateTime.now();
    if (magnitude < shakeThreshold ||
        now.difference(_lastShake) < const Duration(milliseconds: 900)) {
      return;
    }

    _lastShake = now;
    _triggerTimer?.cancel();
    _showOverlay();
  }
}
