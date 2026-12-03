// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'study_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudyProgress {

 String get wordId; double get stability; double get difficulty; int get elapsedDays; int get scheduledDays; int get repetitions; int get lapses; FsrsState get state; DateTime get dueAt; DateTime? get lastReviewedAt; DateTime get updatedAt; bool get isDirty; bool get isExcluded;
/// Create a copy of StudyProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudyProgressCopyWith<StudyProgress> get copyWith => _$StudyProgressCopyWithImpl<StudyProgress>(this as StudyProgress, _$identity);

  /// Serializes this StudyProgress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StudyProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudyProgress&&(identical(other.wordId, _this.wordId) || other.wordId == _this.wordId)&&(identical(other.stability, _this.stability) || other.stability == _this.stability)&&(identical(other.difficulty, _this.difficulty) || other.difficulty == _this.difficulty)&&(identical(other.elapsedDays, _this.elapsedDays) || other.elapsedDays == _this.elapsedDays)&&(identical(other.scheduledDays, _this.scheduledDays) || other.scheduledDays == _this.scheduledDays)&&(identical(other.repetitions, _this.repetitions) || other.repetitions == _this.repetitions)&&(identical(other.lapses, _this.lapses) || other.lapses == _this.lapses)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt)&&(identical(other.lastReviewedAt, _this.lastReviewedAt) || other.lastReviewedAt == _this.lastReviewedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDirty, _this.isDirty) || other.isDirty == _this.isDirty)&&(identical(other.isExcluded, _this.isExcluded) || other.isExcluded == _this.isExcluded));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudyProgress;
  return Object.hash(runtimeType,_this.wordId,_this.stability,_this.difficulty,_this.elapsedDays,_this.scheduledDays,_this.repetitions,_this.lapses,_this.state,_this.dueAt,_this.lastReviewedAt,_this.updatedAt,_this.isDirty,_this.isExcluded);
}

@override
String toString() {
  final _this = this as StudyProgress;
  return 'StudyProgress(wordId: ${_this.wordId}, stability: ${_this.stability}, difficulty: ${_this.difficulty}, elapsedDays: ${_this.elapsedDays}, scheduledDays: ${_this.scheduledDays}, repetitions: ${_this.repetitions}, lapses: ${_this.lapses}, state: ${_this.state}, dueAt: ${_this.dueAt}, lastReviewedAt: ${_this.lastReviewedAt}, updatedAt: ${_this.updatedAt}, isDirty: ${_this.isDirty}, isExcluded: ${_this.isExcluded})';
}


}

/// @nodoc
abstract mixin class $StudyProgressCopyWith<$Res>  {
  factory $StudyProgressCopyWith(StudyProgress value, $Res Function(StudyProgress) _then) = _$StudyProgressCopyWithImpl;
@useResult
$Res call({
 String wordId, double stability, double difficulty, int elapsedDays, int scheduledDays, int repetitions, int lapses, FsrsState state, DateTime dueAt, DateTime? lastReviewedAt, DateTime updatedAt, bool isDirty, bool isExcluded
});




}
/// @nodoc
class _$StudyProgressCopyWithImpl<$Res>
    implements $StudyProgressCopyWith<$Res> {
  _$StudyProgressCopyWithImpl(this._self, this._then);

  final StudyProgress _self;
  final $Res Function(StudyProgress) _then;

/// Create a copy of StudyProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? wordId = null,Object? stability = null,Object? difficulty = null,Object? elapsedDays = null,Object? scheduledDays = null,Object? repetitions = null,Object? lapses = null,Object? state = null,Object? dueAt = null,Object? lastReviewedAt = freezed,Object? updatedAt = null,Object? isDirty = null,Object? isExcluded = null,}) {
  return _then(StudyProgress(
wordId: null == wordId ? _self.wordId : wordId // ignore: cast_nullable_to_non_nullable
as String,stability: null == stability ? _self.stability : stability // ignore: cast_nullable_to_non_nullable
as double,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as double,elapsedDays: null == elapsedDays ? _self.elapsedDays : elapsedDays // ignore: cast_nullable_to_non_nullable
as int,scheduledDays: null == scheduledDays ? _self.scheduledDays : scheduledDays // ignore: cast_nullable_to_non_nullable
as int,repetitions: null == repetitions ? _self.repetitions : repetitions // ignore: cast_nullable_to_non_nullable
as int,lapses: null == lapses ? _self.lapses : lapses // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as FsrsState,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastReviewedAt: freezed == lastReviewedAt ? _self.lastReviewedAt : lastReviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,isExcluded: null == isExcluded ? _self.isExcluded : isExcluded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StudyProgress].
extension StudyProgressPatterns on StudyProgress {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudyProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudyProgress() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudyProgress value)  $default,){
final _that = this;
switch (_that) {
case _StudyProgress():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudyProgress value)?  $default,){
final _that = this;
switch (_that) {
case _StudyProgress() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String wordId,  double stability,  double difficulty,  int elapsedDays,  int scheduledDays,  int repetitions,  int lapses,  FsrsState state,  DateTime dueAt,  DateTime? lastReviewedAt,  DateTime updatedAt,  bool isDirty,  bool isExcluded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudyProgress() when $default != null:
return $default(_that.wordId,_that.stability,_that.difficulty,_that.elapsedDays,_that.scheduledDays,_that.repetitions,_that.lapses,_that.state,_that.dueAt,_that.lastReviewedAt,_that.updatedAt,_that.isDirty,_that.isExcluded);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String wordId,  double stability,  double difficulty,  int elapsedDays,  int scheduledDays,  int repetitions,  int lapses,  FsrsState state,  DateTime dueAt,  DateTime? lastReviewedAt,  DateTime updatedAt,  bool isDirty,  bool isExcluded)  $default,) {final _that = this;
switch (_that) {
case _StudyProgress():
return $default(_that.wordId,_that.stability,_that.difficulty,_that.elapsedDays,_that.scheduledDays,_that.repetitions,_that.lapses,_that.state,_that.dueAt,_that.lastReviewedAt,_that.updatedAt,_that.isDirty,_that.isExcluded);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String wordId,  double stability,  double difficulty,  int elapsedDays,  int scheduledDays,  int repetitions,  int lapses,  FsrsState state,  DateTime dueAt,  DateTime? lastReviewedAt,  DateTime updatedAt,  bool isDirty,  bool isExcluded)?  $default,) {final _that = this;
switch (_that) {
case _StudyProgress() when $default != null:
return $default(_that.wordId,_that.stability,_that.difficulty,_that.elapsedDays,_that.scheduledDays,_that.repetitions,_that.lapses,_that.state,_that.dueAt,_that.lastReviewedAt,_that.updatedAt,_that.isDirty,_that.isExcluded);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudyProgress implements StudyProgress {
  const _StudyProgress({required this.wordId, required this.stability, required this.difficulty, required this.elapsedDays, required this.scheduledDays, required this.repetitions, required this.lapses, required this.state, required this.dueAt, this.lastReviewedAt, required this.updatedAt, this.isDirty = true, this.isExcluded = false});
  factory _StudyProgress.fromJson(Map<String, dynamic> json) => _$StudyProgressFromJson(json);

@override final  String wordId;
@override final  double stability;
@override final  double difficulty;
@override final  int elapsedDays;
@override final  int scheduledDays;
@override final  int repetitions;
@override final  int lapses;
@override final  FsrsState state;
@override final  DateTime dueAt;
@override final  DateTime? lastReviewedAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  bool isDirty;
@override@JsonKey() final  bool isExcluded;

/// Create a copy of StudyProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudyProgressCopyWith<_StudyProgress> get copyWith => __$StudyProgressCopyWithImpl<_StudyProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudyProgressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudyProgress&&(identical(other.wordId, wordId) || other.wordId == wordId)&&(identical(other.stability, stability) || other.stability == stability)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.elapsedDays, elapsedDays) || other.elapsedDays == elapsedDays)&&(identical(other.scheduledDays, scheduledDays) || other.scheduledDays == scheduledDays)&&(identical(other.repetitions, repetitions) || other.repetitions == repetitions)&&(identical(other.lapses, lapses) || other.lapses == lapses)&&(identical(other.state, state) || other.state == state)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.lastReviewedAt, lastReviewedAt) || other.lastReviewedAt == lastReviewedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDirty, isDirty) || other.isDirty == isDirty)&&(identical(other.isExcluded, isExcluded) || other.isExcluded == isExcluded));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,wordId,stability,difficulty,elapsedDays,scheduledDays,repetitions,lapses,state,dueAt,lastReviewedAt,updatedAt,isDirty,isExcluded);
}

@override
String toString() {
    return 'StudyProgress(wordId: $wordId, stability: $stability, difficulty: $difficulty, elapsedDays: $elapsedDays, scheduledDays: $scheduledDays, repetitions: $repetitions, lapses: $lapses, state: $state, dueAt: $dueAt, lastReviewedAt: $lastReviewedAt, updatedAt: $updatedAt, isDirty: $isDirty, isExcluded: $isExcluded)';
}


}

/// @nodoc
abstract mixin class _$StudyProgressCopyWith<$Res> implements $StudyProgressCopyWith<$Res> {
  factory _$StudyProgressCopyWith(_StudyProgress value, $Res Function(_StudyProgress) _then) = __$StudyProgressCopyWithImpl;
@override @useResult
$Res call({
 String wordId, double stability, double difficulty, int elapsedDays, int scheduledDays, int repetitions, int lapses, FsrsState state, DateTime dueAt, DateTime? lastReviewedAt, DateTime updatedAt, bool isDirty, bool isExcluded
});




}
/// @nodoc
class __$StudyProgressCopyWithImpl<$Res>
    implements _$StudyProgressCopyWith<$Res> {
  __$StudyProgressCopyWithImpl(this._self, this._then);

  final _StudyProgress _self;
  final $Res Function(_StudyProgress) _then;

/// Create a copy of StudyProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? wordId = null,Object? stability = null,Object? difficulty = null,Object? elapsedDays = null,Object? scheduledDays = null,Object? repetitions = null,Object? lapses = null,Object? state = null,Object? dueAt = null,Object? lastReviewedAt = freezed,Object? updatedAt = null,Object? isDirty = null,Object? isExcluded = null,}) {
  return _then(_StudyProgress(
wordId: null == wordId ? _self.wordId : wordId // ignore: cast_nullable_to_non_nullable
as String,stability: null == stability ? _self.stability : stability // ignore: cast_nullable_to_non_nullable
as double,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as double,elapsedDays: null == elapsedDays ? _self.elapsedDays : elapsedDays // ignore: cast_nullable_to_non_nullable
as int,scheduledDays: null == scheduledDays ? _self.scheduledDays : scheduledDays // ignore: cast_nullable_to_non_nullable
as int,repetitions: null == repetitions ? _self.repetitions : repetitions // ignore: cast_nullable_to_non_nullable
as int,lapses: null == lapses ? _self.lapses : lapses // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as FsrsState,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastReviewedAt: freezed == lastReviewedAt ? _self.lastReviewedAt : lastReviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,isExcluded: null == isExcluded ? _self.isExcluded : isExcluded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$GrammarAttempt {

 String get sentenceId; bool get isCorrect; int get wrongCount; DateTime get lastAttemptedAt; DateTime get updatedAt; bool get isDirty;
/// Create a copy of GrammarAttempt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GrammarAttemptCopyWith<GrammarAttempt> get copyWith => _$GrammarAttemptCopyWithImpl<GrammarAttempt>(this as GrammarAttempt, _$identity);

  /// Serializes this GrammarAttempt to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GrammarAttempt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GrammarAttempt&&(identical(other.sentenceId, _this.sentenceId) || other.sentenceId == _this.sentenceId)&&(identical(other.isCorrect, _this.isCorrect) || other.isCorrect == _this.isCorrect)&&(identical(other.wrongCount, _this.wrongCount) || other.wrongCount == _this.wrongCount)&&(identical(other.lastAttemptedAt, _this.lastAttemptedAt) || other.lastAttemptedAt == _this.lastAttemptedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDirty, _this.isDirty) || other.isDirty == _this.isDirty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GrammarAttempt;
  return Object.hash(runtimeType,_this.sentenceId,_this.isCorrect,_this.wrongCount,_this.lastAttemptedAt,_this.updatedAt,_this.isDirty);
}

@override
String toString() {
  final _this = this as GrammarAttempt;
  return 'GrammarAttempt(sentenceId: ${_this.sentenceId}, isCorrect: ${_this.isCorrect}, wrongCount: ${_this.wrongCount}, lastAttemptedAt: ${_this.lastAttemptedAt}, updatedAt: ${_this.updatedAt}, isDirty: ${_this.isDirty})';
}


}

/// @nodoc
abstract mixin class $GrammarAttemptCopyWith<$Res>  {
  factory $GrammarAttemptCopyWith(GrammarAttempt value, $Res Function(GrammarAttempt) _then) = _$GrammarAttemptCopyWithImpl;
@useResult
$Res call({
 String sentenceId, bool isCorrect, int wrongCount, DateTime lastAttemptedAt, DateTime updatedAt, bool isDirty
});




}
/// @nodoc
class _$GrammarAttemptCopyWithImpl<$Res>
    implements $GrammarAttemptCopyWith<$Res> {
  _$GrammarAttemptCopyWithImpl(this._self, this._then);

  final GrammarAttempt _self;
  final $Res Function(GrammarAttempt) _then;

/// Create a copy of GrammarAttempt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sentenceId = null,Object? isCorrect = null,Object? wrongCount = null,Object? lastAttemptedAt = null,Object? updatedAt = null,Object? isDirty = null,}) {
  return _then(GrammarAttempt(
sentenceId: null == sentenceId ? _self.sentenceId : sentenceId // ignore: cast_nullable_to_non_nullable
as String,isCorrect: null == isCorrect ? _self.isCorrect : isCorrect // ignore: cast_nullable_to_non_nullable
as bool,wrongCount: null == wrongCount ? _self.wrongCount : wrongCount // ignore: cast_nullable_to_non_nullable
as int,lastAttemptedAt: null == lastAttemptedAt ? _self.lastAttemptedAt : lastAttemptedAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GrammarAttempt].
extension GrammarAttemptPatterns on GrammarAttempt {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GrammarAttempt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GrammarAttempt() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GrammarAttempt value)  $default,){
final _that = this;
switch (_that) {
case _GrammarAttempt():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GrammarAttempt value)?  $default,){
final _that = this;
switch (_that) {
case _GrammarAttempt() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sentenceId,  bool isCorrect,  int wrongCount,  DateTime lastAttemptedAt,  DateTime updatedAt,  bool isDirty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GrammarAttempt() when $default != null:
return $default(_that.sentenceId,_that.isCorrect,_that.wrongCount,_that.lastAttemptedAt,_that.updatedAt,_that.isDirty);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sentenceId,  bool isCorrect,  int wrongCount,  DateTime lastAttemptedAt,  DateTime updatedAt,  bool isDirty)  $default,) {final _that = this;
switch (_that) {
case _GrammarAttempt():
return $default(_that.sentenceId,_that.isCorrect,_that.wrongCount,_that.lastAttemptedAt,_that.updatedAt,_that.isDirty);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sentenceId,  bool isCorrect,  int wrongCount,  DateTime lastAttemptedAt,  DateTime updatedAt,  bool isDirty)?  $default,) {final _that = this;
switch (_that) {
case _GrammarAttempt() when $default != null:
return $default(_that.sentenceId,_that.isCorrect,_that.wrongCount,_that.lastAttemptedAt,_that.updatedAt,_that.isDirty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GrammarAttempt implements GrammarAttempt {
  const _GrammarAttempt({required this.sentenceId, required this.isCorrect, required this.wrongCount, required this.lastAttemptedAt, required this.updatedAt, this.isDirty = true});
  factory _GrammarAttempt.fromJson(Map<String, dynamic> json) => _$GrammarAttemptFromJson(json);

@override final  String sentenceId;
@override final  bool isCorrect;
@override final  int wrongCount;
@override final  DateTime lastAttemptedAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  bool isDirty;

/// Create a copy of GrammarAttempt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GrammarAttemptCopyWith<_GrammarAttempt> get copyWith => __$GrammarAttemptCopyWithImpl<_GrammarAttempt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GrammarAttemptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GrammarAttempt&&(identical(other.sentenceId, sentenceId) || other.sentenceId == sentenceId)&&(identical(other.isCorrect, isCorrect) || other.isCorrect == isCorrect)&&(identical(other.wrongCount, wrongCount) || other.wrongCount == wrongCount)&&(identical(other.lastAttemptedAt, lastAttemptedAt) || other.lastAttemptedAt == lastAttemptedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDirty, isDirty) || other.isDirty == isDirty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sentenceId,isCorrect,wrongCount,lastAttemptedAt,updatedAt,isDirty);
}

@override
String toString() {
    return 'GrammarAttempt(sentenceId: $sentenceId, isCorrect: $isCorrect, wrongCount: $wrongCount, lastAttemptedAt: $lastAttemptedAt, updatedAt: $updatedAt, isDirty: $isDirty)';
}


}

/// @nodoc
abstract mixin class _$GrammarAttemptCopyWith<$Res> implements $GrammarAttemptCopyWith<$Res> {
  factory _$GrammarAttemptCopyWith(_GrammarAttempt value, $Res Function(_GrammarAttempt) _then) = __$GrammarAttemptCopyWithImpl;
@override @useResult
$Res call({
 String sentenceId, bool isCorrect, int wrongCount, DateTime lastAttemptedAt, DateTime updatedAt, bool isDirty
});




}
/// @nodoc
class __$GrammarAttemptCopyWithImpl<$Res>
    implements _$GrammarAttemptCopyWith<$Res> {
  __$GrammarAttemptCopyWithImpl(this._self, this._then);

  final _GrammarAttempt _self;
  final $Res Function(_GrammarAttempt) _then;

/// Create a copy of GrammarAttempt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sentenceId = null,Object? isCorrect = null,Object? wrongCount = null,Object? lastAttemptedAt = null,Object? updatedAt = null,Object? isDirty = null,}) {
  return _then(_GrammarAttempt(
sentenceId: null == sentenceId ? _self.sentenceId : sentenceId // ignore: cast_nullable_to_non_nullable
as String,isCorrect: null == isCorrect ? _self.isCorrect : isCorrect // ignore: cast_nullable_to_non_nullable
as bool,wrongCount: null == wrongCount ? _self.wrongCount : wrongCount // ignore: cast_nullable_to_non_nullable
as int,lastAttemptedAt: null == lastAttemptedAt ? _self.lastAttemptedAt : lastAttemptedAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$BundleManifest {

 String get bundleId; int get bundleVersion; DateTime get publishedAt; int get wordCount; int get sentenceCount; String get sha256; String? get updateNotice;
/// Create a copy of BundleManifest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BundleManifestCopyWith<BundleManifest> get copyWith => _$BundleManifestCopyWithImpl<BundleManifest>(this as BundleManifest, _$identity);

  /// Serializes this BundleManifest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BundleManifest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BundleManifest&&(identical(other.bundleId, _this.bundleId) || other.bundleId == _this.bundleId)&&(identical(other.bundleVersion, _this.bundleVersion) || other.bundleVersion == _this.bundleVersion)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.wordCount, _this.wordCount) || other.wordCount == _this.wordCount)&&(identical(other.sentenceCount, _this.sentenceCount) || other.sentenceCount == _this.sentenceCount)&&(identical(other.sha256, _this.sha256) || other.sha256 == _this.sha256)&&(identical(other.updateNotice, _this.updateNotice) || other.updateNotice == _this.updateNotice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BundleManifest;
  return Object.hash(runtimeType,_this.bundleId,_this.bundleVersion,_this.publishedAt,_this.wordCount,_this.sentenceCount,_this.sha256,_this.updateNotice);
}

@override
String toString() {
  final _this = this as BundleManifest;
  return 'BundleManifest(bundleId: ${_this.bundleId}, bundleVersion: ${_this.bundleVersion}, publishedAt: ${_this.publishedAt}, wordCount: ${_this.wordCount}, sentenceCount: ${_this.sentenceCount}, sha256: ${_this.sha256}, updateNotice: ${_this.updateNotice})';
}


}

/// @nodoc
abstract mixin class $BundleManifestCopyWith<$Res>  {
  factory $BundleManifestCopyWith(BundleManifest value, $Res Function(BundleManifest) _then) = _$BundleManifestCopyWithImpl;
@useResult
$Res call({
 String bundleId, int bundleVersion, DateTime publishedAt, int wordCount, int sentenceCount, String sha256, String? updateNotice
});




}
/// @nodoc
class _$BundleManifestCopyWithImpl<$Res>
    implements $BundleManifestCopyWith<$Res> {
  _$BundleManifestCopyWithImpl(this._self, this._then);

  final BundleManifest _self;
  final $Res Function(BundleManifest) _then;

/// Create a copy of BundleManifest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bundleId = null,Object? bundleVersion = null,Object? publishedAt = null,Object? wordCount = null,Object? sentenceCount = null,Object? sha256 = null,Object? updateNotice = freezed,}) {
  return _then(BundleManifest(
bundleId: null == bundleId ? _self.bundleId : bundleId // ignore: cast_nullable_to_non_nullable
as String,bundleVersion: null == bundleVersion ? _self.bundleVersion : bundleVersion // ignore: cast_nullable_to_non_nullable
as int,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,wordCount: null == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int,sentenceCount: null == sentenceCount ? _self.sentenceCount : sentenceCount // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,updateNotice: freezed == updateNotice ? _self.updateNotice : updateNotice // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BundleManifest].
extension BundleManifestPatterns on BundleManifest {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BundleManifest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BundleManifest() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BundleManifest value)  $default,){
final _that = this;
switch (_that) {
case _BundleManifest():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BundleManifest value)?  $default,){
final _that = this;
switch (_that) {
case _BundleManifest() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bundleId,  int bundleVersion,  DateTime publishedAt,  int wordCount,  int sentenceCount,  String sha256,  String? updateNotice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BundleManifest() when $default != null:
return $default(_that.bundleId,_that.bundleVersion,_that.publishedAt,_that.wordCount,_that.sentenceCount,_that.sha256,_that.updateNotice);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bundleId,  int bundleVersion,  DateTime publishedAt,  int wordCount,  int sentenceCount,  String sha256,  String? updateNotice)  $default,) {final _that = this;
switch (_that) {
case _BundleManifest():
return $default(_that.bundleId,_that.bundleVersion,_that.publishedAt,_that.wordCount,_that.sentenceCount,_that.sha256,_that.updateNotice);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bundleId,  int bundleVersion,  DateTime publishedAt,  int wordCount,  int sentenceCount,  String sha256,  String? updateNotice)?  $default,) {final _that = this;
switch (_that) {
case _BundleManifest() when $default != null:
return $default(_that.bundleId,_that.bundleVersion,_that.publishedAt,_that.wordCount,_that.sentenceCount,_that.sha256,_that.updateNotice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BundleManifest implements BundleManifest {
  const _BundleManifest({required this.bundleId, required this.bundleVersion, required this.publishedAt, required this.wordCount, required this.sentenceCount, required this.sha256, this.updateNotice});
  factory _BundleManifest.fromJson(Map<String, dynamic> json) => _$BundleManifestFromJson(json);

@override final  String bundleId;
@override final  int bundleVersion;
@override final  DateTime publishedAt;
@override final  int wordCount;
@override final  int sentenceCount;
@override final  String sha256;
@override final  String? updateNotice;

/// Create a copy of BundleManifest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BundleManifestCopyWith<_BundleManifest> get copyWith => __$BundleManifestCopyWithImpl<_BundleManifest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BundleManifestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BundleManifest&&(identical(other.bundleId, bundleId) || other.bundleId == bundleId)&&(identical(other.bundleVersion, bundleVersion) || other.bundleVersion == bundleVersion)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount)&&(identical(other.sentenceCount, sentenceCount) || other.sentenceCount == sentenceCount)&&(identical(other.sha256, sha256) || other.sha256 == sha256)&&(identical(other.updateNotice, updateNotice) || other.updateNotice == updateNotice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bundleId,bundleVersion,publishedAt,wordCount,sentenceCount,sha256,updateNotice);
}

@override
String toString() {
    return 'BundleManifest(bundleId: $bundleId, bundleVersion: $bundleVersion, publishedAt: $publishedAt, wordCount: $wordCount, sentenceCount: $sentenceCount, sha256: $sha256, updateNotice: $updateNotice)';
}


}

/// @nodoc
abstract mixin class _$BundleManifestCopyWith<$Res> implements $BundleManifestCopyWith<$Res> {
  factory _$BundleManifestCopyWith(_BundleManifest value, $Res Function(_BundleManifest) _then) = __$BundleManifestCopyWithImpl;
@override @useResult
$Res call({
 String bundleId, int bundleVersion, DateTime publishedAt, int wordCount, int sentenceCount, String sha256, String? updateNotice
});




}
/// @nodoc
class __$BundleManifestCopyWithImpl<$Res>
    implements _$BundleManifestCopyWith<$Res> {
  __$BundleManifestCopyWithImpl(this._self, this._then);

  final _BundleManifest _self;
  final $Res Function(_BundleManifest) _then;

/// Create a copy of BundleManifest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bundleId = null,Object? bundleVersion = null,Object? publishedAt = null,Object? wordCount = null,Object? sentenceCount = null,Object? sha256 = null,Object? updateNotice = freezed,}) {
  return _then(_BundleManifest(
bundleId: null == bundleId ? _self.bundleId : bundleId // ignore: cast_nullable_to_non_nullable
as String,bundleVersion: null == bundleVersion ? _self.bundleVersion : bundleVersion // ignore: cast_nullable_to_non_nullable
as int,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,wordCount: null == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int,sentenceCount: null == sentenceCount ? _self.sentenceCount : sentenceCount // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,updateNotice: freezed == updateNotice ? _self.updateNotice : updateNotice // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
