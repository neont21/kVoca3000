// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'grammar_sentence.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChunkToken {

 int get startIndex; int get endIndex; ChunkRole get role; String get label; bool get parenthesized;
/// Create a copy of ChunkToken
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChunkTokenCopyWith<ChunkToken> get copyWith => _$ChunkTokenCopyWithImpl<ChunkToken>(this as ChunkToken, _$identity);

  /// Serializes this ChunkToken to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChunkToken;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChunkToken&&(identical(other.startIndex, _this.startIndex) || other.startIndex == _this.startIndex)&&(identical(other.endIndex, _this.endIndex) || other.endIndex == _this.endIndex)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.parenthesized, _this.parenthesized) || other.parenthesized == _this.parenthesized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChunkToken;
  return Object.hash(runtimeType,_this.startIndex,_this.endIndex,_this.role,_this.label,_this.parenthesized);
}

@override
String toString() {
  final _this = this as ChunkToken;
  return 'ChunkToken(startIndex: ${_this.startIndex}, endIndex: ${_this.endIndex}, role: ${_this.role}, label: ${_this.label}, parenthesized: ${_this.parenthesized})';
}


}

/// @nodoc
abstract mixin class $ChunkTokenCopyWith<$Res>  {
  factory $ChunkTokenCopyWith(ChunkToken value, $Res Function(ChunkToken) _then) = _$ChunkTokenCopyWithImpl;
@useResult
$Res call({
 int startIndex, int endIndex, ChunkRole role, String label, bool parenthesized
});




}
/// @nodoc
class _$ChunkTokenCopyWithImpl<$Res>
    implements $ChunkTokenCopyWith<$Res> {
  _$ChunkTokenCopyWithImpl(this._self, this._then);

  final ChunkToken _self;
  final $Res Function(ChunkToken) _then;

/// Create a copy of ChunkToken
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startIndex = null,Object? endIndex = null,Object? role = null,Object? label = null,Object? parenthesized = null,}) {
  return _then(ChunkToken(
startIndex: null == startIndex ? _self.startIndex : startIndex // ignore: cast_nullable_to_non_nullable
as int,endIndex: null == endIndex ? _self.endIndex : endIndex // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ChunkRole,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,parenthesized: null == parenthesized ? _self.parenthesized : parenthesized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChunkToken].
extension ChunkTokenPatterns on ChunkToken {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChunkToken value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChunkToken() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChunkToken value)  $default,){
final _that = this;
switch (_that) {
case _ChunkToken():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChunkToken value)?  $default,){
final _that = this;
switch (_that) {
case _ChunkToken() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int startIndex,  int endIndex,  ChunkRole role,  String label,  bool parenthesized)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChunkToken() when $default != null:
return $default(_that.startIndex,_that.endIndex,_that.role,_that.label,_that.parenthesized);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int startIndex,  int endIndex,  ChunkRole role,  String label,  bool parenthesized)  $default,) {final _that = this;
switch (_that) {
case _ChunkToken():
return $default(_that.startIndex,_that.endIndex,_that.role,_that.label,_that.parenthesized);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int startIndex,  int endIndex,  ChunkRole role,  String label,  bool parenthesized)?  $default,) {final _that = this;
switch (_that) {
case _ChunkToken() when $default != null:
return $default(_that.startIndex,_that.endIndex,_that.role,_that.label,_that.parenthesized);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChunkToken implements ChunkToken {
  const _ChunkToken({required this.startIndex, required this.endIndex, required this.role, required this.label, this.parenthesized = false});
  factory _ChunkToken.fromJson(Map<String, dynamic> json) => _$ChunkTokenFromJson(json);

@override final  int startIndex;
@override final  int endIndex;
@override final  ChunkRole role;
@override final  String label;
@override@JsonKey() final  bool parenthesized;

/// Create a copy of ChunkToken
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChunkTokenCopyWith<_ChunkToken> get copyWith => __$ChunkTokenCopyWithImpl<_ChunkToken>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChunkTokenToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChunkToken&&(identical(other.startIndex, startIndex) || other.startIndex == startIndex)&&(identical(other.endIndex, endIndex) || other.endIndex == endIndex)&&(identical(other.role, role) || other.role == role)&&(identical(other.label, label) || other.label == label)&&(identical(other.parenthesized, parenthesized) || other.parenthesized == parenthesized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startIndex,endIndex,role,label,parenthesized);
}

@override
String toString() {
    return 'ChunkToken(startIndex: $startIndex, endIndex: $endIndex, role: $role, label: $label, parenthesized: $parenthesized)';
}


}

/// @nodoc
abstract mixin class _$ChunkTokenCopyWith<$Res> implements $ChunkTokenCopyWith<$Res> {
  factory _$ChunkTokenCopyWith(_ChunkToken value, $Res Function(_ChunkToken) _then) = __$ChunkTokenCopyWithImpl;
@override @useResult
$Res call({
 int startIndex, int endIndex, ChunkRole role, String label, bool parenthesized
});




}
/// @nodoc
class __$ChunkTokenCopyWithImpl<$Res>
    implements _$ChunkTokenCopyWith<$Res> {
  __$ChunkTokenCopyWithImpl(this._self, this._then);

  final _ChunkToken _self;
  final $Res Function(_ChunkToken) _then;

/// Create a copy of ChunkToken
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startIndex = null,Object? endIndex = null,Object? role = null,Object? label = null,Object? parenthesized = null,}) {
  return _then(_ChunkToken(
startIndex: null == startIndex ? _self.startIndex : startIndex // ignore: cast_nullable_to_non_nullable
as int,endIndex: null == endIndex ? _self.endIndex : endIndex // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ChunkRole,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,parenthesized: null == parenthesized ? _self.parenthesized : parenthesized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$GrammarSentence {

 String get id; String get englishText; String get koreanTranslation; GrammarCategory get grammarCategory; int get curriculumFormId; String get curriculumFormName; SchoolLevel get recommendedSchoolLevel; List<String> get linkedWordIds; List<ChunkToken> get chunks; List<String> get scrambleTokens;
/// Create a copy of GrammarSentence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GrammarSentenceCopyWith<GrammarSentence> get copyWith => _$GrammarSentenceCopyWithImpl<GrammarSentence>(this as GrammarSentence, _$identity);

  /// Serializes this GrammarSentence to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GrammarSentence;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GrammarSentence&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.englishText, _this.englishText) || other.englishText == _this.englishText)&&(identical(other.koreanTranslation, _this.koreanTranslation) || other.koreanTranslation == _this.koreanTranslation)&&(identical(other.grammarCategory, _this.grammarCategory) || other.grammarCategory == _this.grammarCategory)&&(identical(other.curriculumFormId, _this.curriculumFormId) || other.curriculumFormId == _this.curriculumFormId)&&(identical(other.curriculumFormName, _this.curriculumFormName) || other.curriculumFormName == _this.curriculumFormName)&&(identical(other.recommendedSchoolLevel, _this.recommendedSchoolLevel) || other.recommendedSchoolLevel == _this.recommendedSchoolLevel)&&const DeepCollectionEquality().equals(other.linkedWordIds, _this.linkedWordIds)&&const DeepCollectionEquality().equals(other.chunks, _this.chunks)&&const DeepCollectionEquality().equals(other.scrambleTokens, _this.scrambleTokens));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GrammarSentence;
  return Object.hash(runtimeType,_this.id,_this.englishText,_this.koreanTranslation,_this.grammarCategory,_this.curriculumFormId,_this.curriculumFormName,_this.recommendedSchoolLevel,const DeepCollectionEquality().hash(_this.linkedWordIds),const DeepCollectionEquality().hash(_this.chunks),const DeepCollectionEquality().hash(_this.scrambleTokens));
}

@override
String toString() {
  final _this = this as GrammarSentence;
  return 'GrammarSentence(id: ${_this.id}, englishText: ${_this.englishText}, koreanTranslation: ${_this.koreanTranslation}, grammarCategory: ${_this.grammarCategory}, curriculumFormId: ${_this.curriculumFormId}, curriculumFormName: ${_this.curriculumFormName}, recommendedSchoolLevel: ${_this.recommendedSchoolLevel}, linkedWordIds: ${_this.linkedWordIds}, chunks: ${_this.chunks}, scrambleTokens: ${_this.scrambleTokens})';
}


}

/// @nodoc
abstract mixin class $GrammarSentenceCopyWith<$Res>  {
  factory $GrammarSentenceCopyWith(GrammarSentence value, $Res Function(GrammarSentence) _then) = _$GrammarSentenceCopyWithImpl;
@useResult
$Res call({
 String id, String englishText, String koreanTranslation, GrammarCategory grammarCategory, int curriculumFormId, String curriculumFormName, SchoolLevel recommendedSchoolLevel, List<String> linkedWordIds, List<ChunkToken> chunks, List<String> scrambleTokens
});




}
/// @nodoc
class _$GrammarSentenceCopyWithImpl<$Res>
    implements $GrammarSentenceCopyWith<$Res> {
  _$GrammarSentenceCopyWithImpl(this._self, this._then);

  final GrammarSentence _self;
  final $Res Function(GrammarSentence) _then;

/// Create a copy of GrammarSentence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? englishText = null,Object? koreanTranslation = null,Object? grammarCategory = null,Object? curriculumFormId = null,Object? curriculumFormName = null,Object? recommendedSchoolLevel = null,Object? linkedWordIds = null,Object? chunks = null,Object? scrambleTokens = null,}) {
  return _then(GrammarSentence(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,englishText: null == englishText ? _self.englishText : englishText // ignore: cast_nullable_to_non_nullable
as String,koreanTranslation: null == koreanTranslation ? _self.koreanTranslation : koreanTranslation // ignore: cast_nullable_to_non_nullable
as String,grammarCategory: null == grammarCategory ? _self.grammarCategory : grammarCategory // ignore: cast_nullable_to_non_nullable
as GrammarCategory,curriculumFormId: null == curriculumFormId ? _self.curriculumFormId : curriculumFormId // ignore: cast_nullable_to_non_nullable
as int,curriculumFormName: null == curriculumFormName ? _self.curriculumFormName : curriculumFormName // ignore: cast_nullable_to_non_nullable
as String,recommendedSchoolLevel: null == recommendedSchoolLevel ? _self.recommendedSchoolLevel : recommendedSchoolLevel // ignore: cast_nullable_to_non_nullable
as SchoolLevel,linkedWordIds: null == linkedWordIds ? _self.linkedWordIds : linkedWordIds // ignore: cast_nullable_to_non_nullable
as List<String>,chunks: null == chunks ? _self.chunks : chunks // ignore: cast_nullable_to_non_nullable
as List<ChunkToken>,scrambleTokens: null == scrambleTokens ? _self.scrambleTokens : scrambleTokens // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [GrammarSentence].
extension GrammarSentencePatterns on GrammarSentence {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GrammarSentence value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GrammarSentence() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GrammarSentence value)  $default,){
final _that = this;
switch (_that) {
case _GrammarSentence():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GrammarSentence value)?  $default,){
final _that = this;
switch (_that) {
case _GrammarSentence() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String englishText,  String koreanTranslation,  GrammarCategory grammarCategory,  int curriculumFormId,  String curriculumFormName,  SchoolLevel recommendedSchoolLevel,  List<String> linkedWordIds,  List<ChunkToken> chunks,  List<String> scrambleTokens)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GrammarSentence() when $default != null:
return $default(_that.id,_that.englishText,_that.koreanTranslation,_that.grammarCategory,_that.curriculumFormId,_that.curriculumFormName,_that.recommendedSchoolLevel,_that.linkedWordIds,_that.chunks,_that.scrambleTokens);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String englishText,  String koreanTranslation,  GrammarCategory grammarCategory,  int curriculumFormId,  String curriculumFormName,  SchoolLevel recommendedSchoolLevel,  List<String> linkedWordIds,  List<ChunkToken> chunks,  List<String> scrambleTokens)  $default,) {final _that = this;
switch (_that) {
case _GrammarSentence():
return $default(_that.id,_that.englishText,_that.koreanTranslation,_that.grammarCategory,_that.curriculumFormId,_that.curriculumFormName,_that.recommendedSchoolLevel,_that.linkedWordIds,_that.chunks,_that.scrambleTokens);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String englishText,  String koreanTranslation,  GrammarCategory grammarCategory,  int curriculumFormId,  String curriculumFormName,  SchoolLevel recommendedSchoolLevel,  List<String> linkedWordIds,  List<ChunkToken> chunks,  List<String> scrambleTokens)?  $default,) {final _that = this;
switch (_that) {
case _GrammarSentence() when $default != null:
return $default(_that.id,_that.englishText,_that.koreanTranslation,_that.grammarCategory,_that.curriculumFormId,_that.curriculumFormName,_that.recommendedSchoolLevel,_that.linkedWordIds,_that.chunks,_that.scrambleTokens);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GrammarSentence implements GrammarSentence {
  const _GrammarSentence({required this.id, required this.englishText, required this.koreanTranslation, required this.grammarCategory, required this.curriculumFormId, required this.curriculumFormName, required this.recommendedSchoolLevel,  List<String> linkedWordIds = const <String>[],  List<ChunkToken> chunks = const <ChunkToken>[],  List<String> scrambleTokens = const <String>[]}): _linkedWordIds = linkedWordIds,_chunks = chunks,_scrambleTokens = scrambleTokens;
  factory _GrammarSentence.fromJson(Map<String, dynamic> json) => _$GrammarSentenceFromJson(json);

@override final  String id;
@override final  String englishText;
@override final  String koreanTranslation;
@override final  GrammarCategory grammarCategory;
@override final  int curriculumFormId;
@override final  String curriculumFormName;
@override final  SchoolLevel recommendedSchoolLevel;
 final  List<String> _linkedWordIds;
@override@JsonKey() List<String> get linkedWordIds {
  if (_linkedWordIds is EqualUnmodifiableListView) return _linkedWordIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_linkedWordIds);
}

 final  List<ChunkToken> _chunks;
@override@JsonKey() List<ChunkToken> get chunks {
  if (_chunks is EqualUnmodifiableListView) return _chunks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chunks);
}

 final  List<String> _scrambleTokens;
@override@JsonKey() List<String> get scrambleTokens {
  if (_scrambleTokens is EqualUnmodifiableListView) return _scrambleTokens;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scrambleTokens);
}


/// Create a copy of GrammarSentence
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GrammarSentenceCopyWith<_GrammarSentence> get copyWith => __$GrammarSentenceCopyWithImpl<_GrammarSentence>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GrammarSentenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GrammarSentence&&(identical(other.id, id) || other.id == id)&&(identical(other.englishText, englishText) || other.englishText == englishText)&&(identical(other.koreanTranslation, koreanTranslation) || other.koreanTranslation == koreanTranslation)&&(identical(other.grammarCategory, grammarCategory) || other.grammarCategory == grammarCategory)&&(identical(other.curriculumFormId, curriculumFormId) || other.curriculumFormId == curriculumFormId)&&(identical(other.curriculumFormName, curriculumFormName) || other.curriculumFormName == curriculumFormName)&&(identical(other.recommendedSchoolLevel, recommendedSchoolLevel) || other.recommendedSchoolLevel == recommendedSchoolLevel)&&const DeepCollectionEquality().equals(other.linkedWordIds, _linkedWordIds)&&const DeepCollectionEquality().equals(other.chunks, _chunks)&&const DeepCollectionEquality().equals(other.scrambleTokens, _scrambleTokens));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,englishText,koreanTranslation,grammarCategory,curriculumFormId,curriculumFormName,recommendedSchoolLevel,const DeepCollectionEquality().hash(_linkedWordIds),const DeepCollectionEquality().hash(_chunks),const DeepCollectionEquality().hash(_scrambleTokens));
}

@override
String toString() {
    return 'GrammarSentence(id: $id, englishText: $englishText, koreanTranslation: $koreanTranslation, grammarCategory: $grammarCategory, curriculumFormId: $curriculumFormId, curriculumFormName: $curriculumFormName, recommendedSchoolLevel: $recommendedSchoolLevel, linkedWordIds: $linkedWordIds, chunks: $chunks, scrambleTokens: $scrambleTokens)';
}


}

/// @nodoc
abstract mixin class _$GrammarSentenceCopyWith<$Res> implements $GrammarSentenceCopyWith<$Res> {
  factory _$GrammarSentenceCopyWith(_GrammarSentence value, $Res Function(_GrammarSentence) _then) = __$GrammarSentenceCopyWithImpl;
@override @useResult
$Res call({
 String id, String englishText, String koreanTranslation, GrammarCategory grammarCategory, int curriculumFormId, String curriculumFormName, SchoolLevel recommendedSchoolLevel, List<String> linkedWordIds, List<ChunkToken> chunks, List<String> scrambleTokens
});




}
/// @nodoc
class __$GrammarSentenceCopyWithImpl<$Res>
    implements _$GrammarSentenceCopyWith<$Res> {
  __$GrammarSentenceCopyWithImpl(this._self, this._then);

  final _GrammarSentence _self;
  final $Res Function(_GrammarSentence) _then;

/// Create a copy of GrammarSentence
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? englishText = null,Object? koreanTranslation = null,Object? grammarCategory = null,Object? curriculumFormId = null,Object? curriculumFormName = null,Object? recommendedSchoolLevel = null,Object? linkedWordIds = null,Object? chunks = null,Object? scrambleTokens = null,}) {
  return _then(_GrammarSentence(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,englishText: null == englishText ? _self.englishText : englishText // ignore: cast_nullable_to_non_nullable
as String,koreanTranslation: null == koreanTranslation ? _self.koreanTranslation : koreanTranslation // ignore: cast_nullable_to_non_nullable
as String,grammarCategory: null == grammarCategory ? _self.grammarCategory : grammarCategory // ignore: cast_nullable_to_non_nullable
as GrammarCategory,curriculumFormId: null == curriculumFormId ? _self.curriculumFormId : curriculumFormId // ignore: cast_nullable_to_non_nullable
as int,curriculumFormName: null == curriculumFormName ? _self.curriculumFormName : curriculumFormName // ignore: cast_nullable_to_non_nullable
as String,recommendedSchoolLevel: null == recommendedSchoolLevel ? _self.recommendedSchoolLevel : recommendedSchoolLevel // ignore: cast_nullable_to_non_nullable
as SchoolLevel,linkedWordIds: null == linkedWordIds ? _self._linkedWordIds : linkedWordIds // ignore: cast_nullable_to_non_nullable
as List<String>,chunks: null == chunks ? _self._chunks : chunks // ignore: cast_nullable_to_non_nullable
as List<ChunkToken>,scrambleTokens: null == scrambleTokens ? _self._scrambleTokens : scrambleTokens // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
