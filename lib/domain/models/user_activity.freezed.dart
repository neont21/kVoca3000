// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_activity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserPreferences {

 List<WordLevel> get selectedWordLevels; bool get hideMasteredWords; List<GrammarCategory> get selectedGrammarCategories; DateTime get updatedAt; bool get isDirty;
/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPreferencesCopyWith<UserPreferences> get copyWith => _$UserPreferencesCopyWithImpl<UserPreferences>(this as UserPreferences, _$identity);

  /// Serializes this UserPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserPreferences;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPreferences&&const DeepCollectionEquality().equals(other.selectedWordLevels, _this.selectedWordLevels)&&(identical(other.hideMasteredWords, _this.hideMasteredWords) || other.hideMasteredWords == _this.hideMasteredWords)&&const DeepCollectionEquality().equals(other.selectedGrammarCategories, _this.selectedGrammarCategories)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDirty, _this.isDirty) || other.isDirty == _this.isDirty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserPreferences;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.selectedWordLevels),_this.hideMasteredWords,const DeepCollectionEquality().hash(_this.selectedGrammarCategories),_this.updatedAt,_this.isDirty);
}

@override
String toString() {
  final _this = this as UserPreferences;
  return 'UserPreferences(selectedWordLevels: ${_this.selectedWordLevels}, hideMasteredWords: ${_this.hideMasteredWords}, selectedGrammarCategories: ${_this.selectedGrammarCategories}, updatedAt: ${_this.updatedAt}, isDirty: ${_this.isDirty})';
}


}

/// @nodoc
abstract mixin class $UserPreferencesCopyWith<$Res>  {
  factory $UserPreferencesCopyWith(UserPreferences value, $Res Function(UserPreferences) _then) = _$UserPreferencesCopyWithImpl;
@useResult
$Res call({
 List<WordLevel> selectedWordLevels, bool hideMasteredWords, List<GrammarCategory> selectedGrammarCategories, DateTime updatedAt, bool isDirty
});




}
/// @nodoc
class _$UserPreferencesCopyWithImpl<$Res>
    implements $UserPreferencesCopyWith<$Res> {
  _$UserPreferencesCopyWithImpl(this._self, this._then);

  final UserPreferences _self;
  final $Res Function(UserPreferences) _then;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selectedWordLevels = null,Object? hideMasteredWords = null,Object? selectedGrammarCategories = null,Object? updatedAt = null,Object? isDirty = null,}) {
  return _then(UserPreferences(
selectedWordLevels: null == selectedWordLevels ? _self.selectedWordLevels : selectedWordLevels // ignore: cast_nullable_to_non_nullable
as List<WordLevel>,hideMasteredWords: null == hideMasteredWords ? _self.hideMasteredWords : hideMasteredWords // ignore: cast_nullable_to_non_nullable
as bool,selectedGrammarCategories: null == selectedGrammarCategories ? _self.selectedGrammarCategories : selectedGrammarCategories // ignore: cast_nullable_to_non_nullable
as List<GrammarCategory>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UserPreferences].
extension UserPreferencesPatterns on UserPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPreferences value)  $default,){
final _that = this;
switch (_that) {
case _UserPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WordLevel> selectedWordLevels,  bool hideMasteredWords,  List<GrammarCategory> selectedGrammarCategories,  DateTime updatedAt,  bool isDirty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
return $default(_that.selectedWordLevels,_that.hideMasteredWords,_that.selectedGrammarCategories,_that.updatedAt,_that.isDirty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WordLevel> selectedWordLevels,  bool hideMasteredWords,  List<GrammarCategory> selectedGrammarCategories,  DateTime updatedAt,  bool isDirty)  $default,) {final _that = this;
switch (_that) {
case _UserPreferences():
return $default(_that.selectedWordLevels,_that.hideMasteredWords,_that.selectedGrammarCategories,_that.updatedAt,_that.isDirty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WordLevel> selectedWordLevels,  bool hideMasteredWords,  List<GrammarCategory> selectedGrammarCategories,  DateTime updatedAt,  bool isDirty)?  $default,) {final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
return $default(_that.selectedWordLevels,_that.hideMasteredWords,_that.selectedGrammarCategories,_that.updatedAt,_that.isDirty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserPreferences implements UserPreferences {
  const _UserPreferences({required  List<WordLevel> selectedWordLevels, this.hideMasteredWords = false, required  List<GrammarCategory> selectedGrammarCategories, required this.updatedAt, this.isDirty = true}): _selectedWordLevels = selectedWordLevels,_selectedGrammarCategories = selectedGrammarCategories;
  factory _UserPreferences.fromJson(Map<String, dynamic> json) => _$UserPreferencesFromJson(json);

 final  List<WordLevel> _selectedWordLevels;
@override List<WordLevel> get selectedWordLevels {
  if (_selectedWordLevels is EqualUnmodifiableListView) return _selectedWordLevels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_selectedWordLevels);
}

@override@JsonKey() final  bool hideMasteredWords;
 final  List<GrammarCategory> _selectedGrammarCategories;
@override List<GrammarCategory> get selectedGrammarCategories {
  if (_selectedGrammarCategories is EqualUnmodifiableListView) return _selectedGrammarCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_selectedGrammarCategories);
}

@override final  DateTime updatedAt;
@override@JsonKey() final  bool isDirty;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPreferencesCopyWith<_UserPreferences> get copyWith => __$UserPreferencesCopyWithImpl<_UserPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPreferences&&const DeepCollectionEquality().equals(other.selectedWordLevels, _selectedWordLevels)&&(identical(other.hideMasteredWords, hideMasteredWords) || other.hideMasteredWords == hideMasteredWords)&&const DeepCollectionEquality().equals(other.selectedGrammarCategories, _selectedGrammarCategories)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDirty, isDirty) || other.isDirty == isDirty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_selectedWordLevels),hideMasteredWords,const DeepCollectionEquality().hash(_selectedGrammarCategories),updatedAt,isDirty);
}

@override
String toString() {
    return 'UserPreferences(selectedWordLevels: $selectedWordLevels, hideMasteredWords: $hideMasteredWords, selectedGrammarCategories: $selectedGrammarCategories, updatedAt: $updatedAt, isDirty: $isDirty)';
}


}

/// @nodoc
abstract mixin class _$UserPreferencesCopyWith<$Res> implements $UserPreferencesCopyWith<$Res> {
  factory _$UserPreferencesCopyWith(_UserPreferences value, $Res Function(_UserPreferences) _then) = __$UserPreferencesCopyWithImpl;
@override @useResult
$Res call({
 List<WordLevel> selectedWordLevels, bool hideMasteredWords, List<GrammarCategory> selectedGrammarCategories, DateTime updatedAt, bool isDirty
});




}
/// @nodoc
class __$UserPreferencesCopyWithImpl<$Res>
    implements _$UserPreferencesCopyWith<$Res> {
  __$UserPreferencesCopyWithImpl(this._self, this._then);

  final _UserPreferences _self;
  final $Res Function(_UserPreferences) _then;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedWordLevels = null,Object? hideMasteredWords = null,Object? selectedGrammarCategories = null,Object? updatedAt = null,Object? isDirty = null,}) {
  return _then(_UserPreferences(
selectedWordLevels: null == selectedWordLevels ? _self._selectedWordLevels : selectedWordLevels // ignore: cast_nullable_to_non_nullable
as List<WordLevel>,hideMasteredWords: null == hideMasteredWords ? _self.hideMasteredWords : hideMasteredWords // ignore: cast_nullable_to_non_nullable
as bool,selectedGrammarCategories: null == selectedGrammarCategories ? _self._selectedGrammarCategories : selectedGrammarCategories // ignore: cast_nullable_to_non_nullable
as List<GrammarCategory>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$DailyStudyLog {

 String get dateKey; int get vocabCount; int get grammarCount; DateTime get updatedAt; bool get isDirty;
/// Create a copy of DailyStudyLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyStudyLogCopyWith<DailyStudyLog> get copyWith => _$DailyStudyLogCopyWithImpl<DailyStudyLog>(this as DailyStudyLog, _$identity);

  /// Serializes this DailyStudyLog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailyStudyLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyStudyLog&&(identical(other.dateKey, _this.dateKey) || other.dateKey == _this.dateKey)&&(identical(other.vocabCount, _this.vocabCount) || other.vocabCount == _this.vocabCount)&&(identical(other.grammarCount, _this.grammarCount) || other.grammarCount == _this.grammarCount)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDirty, _this.isDirty) || other.isDirty == _this.isDirty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailyStudyLog;
  return Object.hash(runtimeType,_this.dateKey,_this.vocabCount,_this.grammarCount,_this.updatedAt,_this.isDirty);
}

@override
String toString() {
  final _this = this as DailyStudyLog;
  return 'DailyStudyLog(dateKey: ${_this.dateKey}, vocabCount: ${_this.vocabCount}, grammarCount: ${_this.grammarCount}, updatedAt: ${_this.updatedAt}, isDirty: ${_this.isDirty})';
}


}

/// @nodoc
abstract mixin class $DailyStudyLogCopyWith<$Res>  {
  factory $DailyStudyLogCopyWith(DailyStudyLog value, $Res Function(DailyStudyLog) _then) = _$DailyStudyLogCopyWithImpl;
@useResult
$Res call({
 String dateKey, int vocabCount, int grammarCount, DateTime updatedAt, bool isDirty
});




}
/// @nodoc
class _$DailyStudyLogCopyWithImpl<$Res>
    implements $DailyStudyLogCopyWith<$Res> {
  _$DailyStudyLogCopyWithImpl(this._self, this._then);

  final DailyStudyLog _self;
  final $Res Function(DailyStudyLog) _then;

/// Create a copy of DailyStudyLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dateKey = null,Object? vocabCount = null,Object? grammarCount = null,Object? updatedAt = null,Object? isDirty = null,}) {
  return _then(DailyStudyLog(
dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,vocabCount: null == vocabCount ? _self.vocabCount : vocabCount // ignore: cast_nullable_to_non_nullable
as int,grammarCount: null == grammarCount ? _self.grammarCount : grammarCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyStudyLog].
extension DailyStudyLogPatterns on DailyStudyLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyStudyLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyStudyLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyStudyLog value)  $default,){
final _that = this;
switch (_that) {
case _DailyStudyLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyStudyLog value)?  $default,){
final _that = this;
switch (_that) {
case _DailyStudyLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dateKey,  int vocabCount,  int grammarCount,  DateTime updatedAt,  bool isDirty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyStudyLog() when $default != null:
return $default(_that.dateKey,_that.vocabCount,_that.grammarCount,_that.updatedAt,_that.isDirty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dateKey,  int vocabCount,  int grammarCount,  DateTime updatedAt,  bool isDirty)  $default,) {final _that = this;
switch (_that) {
case _DailyStudyLog():
return $default(_that.dateKey,_that.vocabCount,_that.grammarCount,_that.updatedAt,_that.isDirty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dateKey,  int vocabCount,  int grammarCount,  DateTime updatedAt,  bool isDirty)?  $default,) {final _that = this;
switch (_that) {
case _DailyStudyLog() when $default != null:
return $default(_that.dateKey,_that.vocabCount,_that.grammarCount,_that.updatedAt,_that.isDirty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyStudyLog extends DailyStudyLog {
  const _DailyStudyLog({required this.dateKey, required this.vocabCount, required this.grammarCount, required this.updatedAt, this.isDirty = true}): super._();
  factory _DailyStudyLog.fromJson(Map<String, dynamic> json) => _$DailyStudyLogFromJson(json);

@override final  String dateKey;
@override final  int vocabCount;
@override final  int grammarCount;
@override final  DateTime updatedAt;
@override@JsonKey() final  bool isDirty;

/// Create a copy of DailyStudyLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyStudyLogCopyWith<_DailyStudyLog> get copyWith => __$DailyStudyLogCopyWithImpl<_DailyStudyLog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyStudyLogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyStudyLog&&(identical(other.dateKey, dateKey) || other.dateKey == dateKey)&&(identical(other.vocabCount, vocabCount) || other.vocabCount == vocabCount)&&(identical(other.grammarCount, grammarCount) || other.grammarCount == grammarCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDirty, isDirty) || other.isDirty == isDirty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dateKey,vocabCount,grammarCount,updatedAt,isDirty);
}

@override
String toString() {
    return 'DailyStudyLog(dateKey: $dateKey, vocabCount: $vocabCount, grammarCount: $grammarCount, updatedAt: $updatedAt, isDirty: $isDirty)';
}


}

/// @nodoc
abstract mixin class _$DailyStudyLogCopyWith<$Res> implements $DailyStudyLogCopyWith<$Res> {
  factory _$DailyStudyLogCopyWith(_DailyStudyLog value, $Res Function(_DailyStudyLog) _then) = __$DailyStudyLogCopyWithImpl;
@override @useResult
$Res call({
 String dateKey, int vocabCount, int grammarCount, DateTime updatedAt, bool isDirty
});




}
/// @nodoc
class __$DailyStudyLogCopyWithImpl<$Res>
    implements _$DailyStudyLogCopyWith<$Res> {
  __$DailyStudyLogCopyWithImpl(this._self, this._then);

  final _DailyStudyLog _self;
  final $Res Function(_DailyStudyLog) _then;

/// Create a copy of DailyStudyLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dateKey = null,Object? vocabCount = null,Object? grammarCount = null,Object? updatedAt = null,Object? isDirty = null,}) {
  return _then(_DailyStudyLog(
dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,vocabCount: null == vocabCount ? _self.vocabCount : vocabCount // ignore: cast_nullable_to_non_nullable
as int,grammarCount: null == grammarCount ? _self.grammarCount : grammarCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDirty: null == isDirty ? _self.isDirty : isDirty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
