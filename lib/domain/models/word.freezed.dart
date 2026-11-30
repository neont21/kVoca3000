// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'word.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WordSense {

 String get partOfSpeech; String get koreanMeaning;
/// Create a copy of WordSense
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordSenseCopyWith<WordSense> get copyWith => _$WordSenseCopyWithImpl<WordSense>(this as WordSense, _$identity);

  /// Serializes this WordSense to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WordSense;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WordSense&&(identical(other.partOfSpeech, _this.partOfSpeech) || other.partOfSpeech == _this.partOfSpeech)&&(identical(other.koreanMeaning, _this.koreanMeaning) || other.koreanMeaning == _this.koreanMeaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WordSense;
  return Object.hash(runtimeType,_this.partOfSpeech,_this.koreanMeaning);
}

@override
String toString() {
  final _this = this as WordSense;
  return 'WordSense(partOfSpeech: ${_this.partOfSpeech}, koreanMeaning: ${_this.koreanMeaning})';
}


}

/// @nodoc
abstract mixin class $WordSenseCopyWith<$Res>  {
  factory $WordSenseCopyWith(WordSense value, $Res Function(WordSense) _then) = _$WordSenseCopyWithImpl;
@useResult
$Res call({
 String partOfSpeech, String koreanMeaning
});




}
/// @nodoc
class _$WordSenseCopyWithImpl<$Res>
    implements $WordSenseCopyWith<$Res> {
  _$WordSenseCopyWithImpl(this._self, this._then);

  final WordSense _self;
  final $Res Function(WordSense) _then;

/// Create a copy of WordSense
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? partOfSpeech = null,Object? koreanMeaning = null,}) {
  return _then(WordSense(
partOfSpeech: null == partOfSpeech ? _self.partOfSpeech : partOfSpeech // ignore: cast_nullable_to_non_nullable
as String,koreanMeaning: null == koreanMeaning ? _self.koreanMeaning : koreanMeaning // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WordSense].
extension WordSensePatterns on WordSense {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WordSense value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WordSense() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WordSense value)  $default,){
final _that = this;
switch (_that) {
case _WordSense():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WordSense value)?  $default,){
final _that = this;
switch (_that) {
case _WordSense() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String partOfSpeech,  String koreanMeaning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WordSense() when $default != null:
return $default(_that.partOfSpeech,_that.koreanMeaning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String partOfSpeech,  String koreanMeaning)  $default,) {final _that = this;
switch (_that) {
case _WordSense():
return $default(_that.partOfSpeech,_that.koreanMeaning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String partOfSpeech,  String koreanMeaning)?  $default,) {final _that = this;
switch (_that) {
case _WordSense() when $default != null:
return $default(_that.partOfSpeech,_that.koreanMeaning);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WordSense implements WordSense {
  const _WordSense({required this.partOfSpeech, required this.koreanMeaning});
  factory _WordSense.fromJson(Map<String, dynamic> json) => _$WordSenseFromJson(json);

@override final  String partOfSpeech;
@override final  String koreanMeaning;

/// Create a copy of WordSense
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordSenseCopyWith<_WordSense> get copyWith => __$WordSenseCopyWithImpl<_WordSense>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordSenseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WordSense&&(identical(other.partOfSpeech, partOfSpeech) || other.partOfSpeech == partOfSpeech)&&(identical(other.koreanMeaning, koreanMeaning) || other.koreanMeaning == koreanMeaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,partOfSpeech,koreanMeaning);
}

@override
String toString() {
    return 'WordSense(partOfSpeech: $partOfSpeech, koreanMeaning: $koreanMeaning)';
}


}

/// @nodoc
abstract mixin class _$WordSenseCopyWith<$Res> implements $WordSenseCopyWith<$Res> {
  factory _$WordSenseCopyWith(_WordSense value, $Res Function(_WordSense) _then) = __$WordSenseCopyWithImpl;
@override @useResult
$Res call({
 String partOfSpeech, String koreanMeaning
});




}
/// @nodoc
class __$WordSenseCopyWithImpl<$Res>
    implements _$WordSenseCopyWith<$Res> {
  __$WordSenseCopyWithImpl(this._self, this._then);

  final _WordSense _self;
  final $Res Function(_WordSense) _then;

/// Create a copy of WordSense
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? partOfSpeech = null,Object? koreanMeaning = null,}) {
  return _then(_WordSense(
partOfSpeech: null == partOfSpeech ? _self.partOfSpeech : partOfSpeech // ignore: cast_nullable_to_non_nullable
as String,koreanMeaning: null == koreanMeaning ? _self.koreanMeaning : koreanMeaning // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Word {

 String get id; String get headword; WordLevel get level; List<String> get variants; List<String> get explicitDerivatives; String? get phoneticIpa; List<WordSense> get senses; String? get exampleSentenceId;
/// Create a copy of Word
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordCopyWith<Word> get copyWith => _$WordCopyWithImpl<Word>(this as Word, _$identity);

  /// Serializes this Word to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Word;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Word&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.headword, _this.headword) || other.headword == _this.headword)&&(identical(other.level, _this.level) || other.level == _this.level)&&const DeepCollectionEquality().equals(other.variants, _this.variants)&&const DeepCollectionEquality().equals(other.explicitDerivatives, _this.explicitDerivatives)&&(identical(other.phoneticIpa, _this.phoneticIpa) || other.phoneticIpa == _this.phoneticIpa)&&const DeepCollectionEquality().equals(other.senses, _this.senses)&&(identical(other.exampleSentenceId, _this.exampleSentenceId) || other.exampleSentenceId == _this.exampleSentenceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Word;
  return Object.hash(runtimeType,_this.id,_this.headword,_this.level,const DeepCollectionEquality().hash(_this.variants),const DeepCollectionEquality().hash(_this.explicitDerivatives),_this.phoneticIpa,const DeepCollectionEquality().hash(_this.senses),_this.exampleSentenceId);
}

@override
String toString() {
  final _this = this as Word;
  return 'Word(id: ${_this.id}, headword: ${_this.headword}, level: ${_this.level}, variants: ${_this.variants}, explicitDerivatives: ${_this.explicitDerivatives}, phoneticIpa: ${_this.phoneticIpa}, senses: ${_this.senses}, exampleSentenceId: ${_this.exampleSentenceId})';
}


}

/// @nodoc
abstract mixin class $WordCopyWith<$Res>  {
  factory $WordCopyWith(Word value, $Res Function(Word) _then) = _$WordCopyWithImpl;
@useResult
$Res call({
 String id, String headword, WordLevel level, List<String> variants, List<String> explicitDerivatives, String? phoneticIpa, List<WordSense> senses, String? exampleSentenceId
});




}
/// @nodoc
class _$WordCopyWithImpl<$Res>
    implements $WordCopyWith<$Res> {
  _$WordCopyWithImpl(this._self, this._then);

  final Word _self;
  final $Res Function(Word) _then;

/// Create a copy of Word
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? headword = null,Object? level = null,Object? variants = null,Object? explicitDerivatives = null,Object? phoneticIpa = freezed,Object? senses = null,Object? exampleSentenceId = freezed,}) {
  return _then(Word(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,headword: null == headword ? _self.headword : headword // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as WordLevel,variants: null == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as List<String>,explicitDerivatives: null == explicitDerivatives ? _self.explicitDerivatives : explicitDerivatives // ignore: cast_nullable_to_non_nullable
as List<String>,phoneticIpa: freezed == phoneticIpa ? _self.phoneticIpa : phoneticIpa // ignore: cast_nullable_to_non_nullable
as String?,senses: null == senses ? _self.senses : senses // ignore: cast_nullable_to_non_nullable
as List<WordSense>,exampleSentenceId: freezed == exampleSentenceId ? _self.exampleSentenceId : exampleSentenceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Word].
extension WordPatterns on Word {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Word value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Word() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Word value)  $default,){
final _that = this;
switch (_that) {
case _Word():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Word value)?  $default,){
final _that = this;
switch (_that) {
case _Word() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String headword,  WordLevel level,  List<String> variants,  List<String> explicitDerivatives,  String? phoneticIpa,  List<WordSense> senses,  String? exampleSentenceId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Word() when $default != null:
return $default(_that.id,_that.headword,_that.level,_that.variants,_that.explicitDerivatives,_that.phoneticIpa,_that.senses,_that.exampleSentenceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String headword,  WordLevel level,  List<String> variants,  List<String> explicitDerivatives,  String? phoneticIpa,  List<WordSense> senses,  String? exampleSentenceId)  $default,) {final _that = this;
switch (_that) {
case _Word():
return $default(_that.id,_that.headword,_that.level,_that.variants,_that.explicitDerivatives,_that.phoneticIpa,_that.senses,_that.exampleSentenceId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String headword,  WordLevel level,  List<String> variants,  List<String> explicitDerivatives,  String? phoneticIpa,  List<WordSense> senses,  String? exampleSentenceId)?  $default,) {final _that = this;
switch (_that) {
case _Word() when $default != null:
return $default(_that.id,_that.headword,_that.level,_that.variants,_that.explicitDerivatives,_that.phoneticIpa,_that.senses,_that.exampleSentenceId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Word implements Word {
  const _Word({required this.id, required this.headword, required this.level,  List<String> variants = const <String>[],  List<String> explicitDerivatives = const <String>[], this.phoneticIpa,  List<WordSense> senses = const <WordSense>[], this.exampleSentenceId}): _variants = variants,_explicitDerivatives = explicitDerivatives,_senses = senses;
  factory _Word.fromJson(Map<String, dynamic> json) => _$WordFromJson(json);

@override final  String id;
@override final  String headword;
@override final  WordLevel level;
 final  List<String> _variants;
@override@JsonKey() List<String> get variants {
  if (_variants is EqualUnmodifiableListView) return _variants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_variants);
}

 final  List<String> _explicitDerivatives;
@override@JsonKey() List<String> get explicitDerivatives {
  if (_explicitDerivatives is EqualUnmodifiableListView) return _explicitDerivatives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_explicitDerivatives);
}

@override final  String? phoneticIpa;
 final  List<WordSense> _senses;
@override@JsonKey() List<WordSense> get senses {
  if (_senses is EqualUnmodifiableListView) return _senses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_senses);
}

@override final  String? exampleSentenceId;

/// Create a copy of Word
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordCopyWith<_Word> get copyWith => __$WordCopyWithImpl<_Word>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Word&&(identical(other.id, id) || other.id == id)&&(identical(other.headword, headword) || other.headword == headword)&&(identical(other.level, level) || other.level == level)&&const DeepCollectionEquality().equals(other.variants, _variants)&&const DeepCollectionEquality().equals(other.explicitDerivatives, _explicitDerivatives)&&(identical(other.phoneticIpa, phoneticIpa) || other.phoneticIpa == phoneticIpa)&&const DeepCollectionEquality().equals(other.senses, _senses)&&(identical(other.exampleSentenceId, exampleSentenceId) || other.exampleSentenceId == exampleSentenceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,headword,level,const DeepCollectionEquality().hash(_variants),const DeepCollectionEquality().hash(_explicitDerivatives),phoneticIpa,const DeepCollectionEquality().hash(_senses),exampleSentenceId);
}

@override
String toString() {
    return 'Word(id: $id, headword: $headword, level: $level, variants: $variants, explicitDerivatives: $explicitDerivatives, phoneticIpa: $phoneticIpa, senses: $senses, exampleSentenceId: $exampleSentenceId)';
}


}

/// @nodoc
abstract mixin class _$WordCopyWith<$Res> implements $WordCopyWith<$Res> {
  factory _$WordCopyWith(_Word value, $Res Function(_Word) _then) = __$WordCopyWithImpl;
@override @useResult
$Res call({
 String id, String headword, WordLevel level, List<String> variants, List<String> explicitDerivatives, String? phoneticIpa, List<WordSense> senses, String? exampleSentenceId
});




}
/// @nodoc
class __$WordCopyWithImpl<$Res>
    implements _$WordCopyWith<$Res> {
  __$WordCopyWithImpl(this._self, this._then);

  final _Word _self;
  final $Res Function(_Word) _then;

/// Create a copy of Word
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? headword = null,Object? level = null,Object? variants = null,Object? explicitDerivatives = null,Object? phoneticIpa = freezed,Object? senses = null,Object? exampleSentenceId = freezed,}) {
  return _then(_Word(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,headword: null == headword ? _self.headword : headword // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as WordLevel,variants: null == variants ? _self._variants : variants // ignore: cast_nullable_to_non_nullable
as List<String>,explicitDerivatives: null == explicitDerivatives ? _self._explicitDerivatives : explicitDerivatives // ignore: cast_nullable_to_non_nullable
as List<String>,phoneticIpa: freezed == phoneticIpa ? _self.phoneticIpa : phoneticIpa // ignore: cast_nullable_to_non_nullable
as String?,senses: null == senses ? _self._senses : senses // ignore: cast_nullable_to_non_nullable
as List<WordSense>,exampleSentenceId: freezed == exampleSentenceId ? _self.exampleSentenceId : exampleSentenceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
