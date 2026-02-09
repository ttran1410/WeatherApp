// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_forecast.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyForecastDay {

 String get date;@JsonKey(name: 'temperature_min') double get temperatureMin;@JsonKey(name: 'temperature_max') double get temperatureMax;@JsonKey(name: 'weather_code') int get weatherCode; double get humidity;@JsonKey(name: 'wind_speed') double get windSpeed;
/// Create a copy of DailyForecastDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyForecastDayCopyWith<DailyForecastDay> get copyWith => _$DailyForecastDayCopyWithImpl<DailyForecastDay>(this as DailyForecastDay, _$identity);

  /// Serializes this DailyForecastDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyForecastDay&&(identical(other.date, date) || other.date == date)&&(identical(other.temperatureMin, temperatureMin) || other.temperatureMin == temperatureMin)&&(identical(other.temperatureMax, temperatureMax) || other.temperatureMax == temperatureMax)&&(identical(other.weatherCode, weatherCode) || other.weatherCode == weatherCode)&&(identical(other.humidity, humidity) || other.humidity == humidity)&&(identical(other.windSpeed, windSpeed) || other.windSpeed == windSpeed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,temperatureMin,temperatureMax,weatherCode,humidity,windSpeed);

@override
String toString() {
  return 'DailyForecastDay(date: $date, temperatureMin: $temperatureMin, temperatureMax: $temperatureMax, weatherCode: $weatherCode, humidity: $humidity, windSpeed: $windSpeed)';
}


}

/// @nodoc
abstract mixin class $DailyForecastDayCopyWith<$Res>  {
  factory $DailyForecastDayCopyWith(DailyForecastDay value, $Res Function(DailyForecastDay) _then) = _$DailyForecastDayCopyWithImpl;
@useResult
$Res call({
 String date,@JsonKey(name: 'temperature_min') double temperatureMin,@JsonKey(name: 'temperature_max') double temperatureMax,@JsonKey(name: 'weather_code') int weatherCode, double humidity,@JsonKey(name: 'wind_speed') double windSpeed
});




}
/// @nodoc
class _$DailyForecastDayCopyWithImpl<$Res>
    implements $DailyForecastDayCopyWith<$Res> {
  _$DailyForecastDayCopyWithImpl(this._self, this._then);

  final DailyForecastDay _self;
  final $Res Function(DailyForecastDay) _then;

/// Create a copy of DailyForecastDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? temperatureMin = null,Object? temperatureMax = null,Object? weatherCode = null,Object? humidity = null,Object? windSpeed = null,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,temperatureMin: null == temperatureMin ? _self.temperatureMin : temperatureMin // ignore: cast_nullable_to_non_nullable
as double,temperatureMax: null == temperatureMax ? _self.temperatureMax : temperatureMax // ignore: cast_nullable_to_non_nullable
as double,weatherCode: null == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as int,humidity: null == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as double,windSpeed: null == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyForecastDay].
extension DailyForecastDayPatterns on DailyForecastDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyForecastDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyForecastDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyForecastDay value)  $default,){
final _that = this;
switch (_that) {
case _DailyForecastDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyForecastDay value)?  $default,){
final _that = this;
switch (_that) {
case _DailyForecastDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date, @JsonKey(name: 'temperature_min')  double temperatureMin, @JsonKey(name: 'temperature_max')  double temperatureMax, @JsonKey(name: 'weather_code')  int weatherCode,  double humidity, @JsonKey(name: 'wind_speed')  double windSpeed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyForecastDay() when $default != null:
return $default(_that.date,_that.temperatureMin,_that.temperatureMax,_that.weatherCode,_that.humidity,_that.windSpeed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date, @JsonKey(name: 'temperature_min')  double temperatureMin, @JsonKey(name: 'temperature_max')  double temperatureMax, @JsonKey(name: 'weather_code')  int weatherCode,  double humidity, @JsonKey(name: 'wind_speed')  double windSpeed)  $default,) {final _that = this;
switch (_that) {
case _DailyForecastDay():
return $default(_that.date,_that.temperatureMin,_that.temperatureMax,_that.weatherCode,_that.humidity,_that.windSpeed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date, @JsonKey(name: 'temperature_min')  double temperatureMin, @JsonKey(name: 'temperature_max')  double temperatureMax, @JsonKey(name: 'weather_code')  int weatherCode,  double humidity, @JsonKey(name: 'wind_speed')  double windSpeed)?  $default,) {final _that = this;
switch (_that) {
case _DailyForecastDay() when $default != null:
return $default(_that.date,_that.temperatureMin,_that.temperatureMax,_that.weatherCode,_that.humidity,_that.windSpeed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyForecastDay implements DailyForecastDay {
  const _DailyForecastDay({required this.date, @JsonKey(name: 'temperature_min') required this.temperatureMin, @JsonKey(name: 'temperature_max') required this.temperatureMax, @JsonKey(name: 'weather_code') required this.weatherCode, required this.humidity, @JsonKey(name: 'wind_speed') required this.windSpeed});
  factory _DailyForecastDay.fromJson(Map<String, dynamic> json) => _$DailyForecastDayFromJson(json);

@override final  String date;
@override@JsonKey(name: 'temperature_min') final  double temperatureMin;
@override@JsonKey(name: 'temperature_max') final  double temperatureMax;
@override@JsonKey(name: 'weather_code') final  int weatherCode;
@override final  double humidity;
@override@JsonKey(name: 'wind_speed') final  double windSpeed;

/// Create a copy of DailyForecastDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyForecastDayCopyWith<_DailyForecastDay> get copyWith => __$DailyForecastDayCopyWithImpl<_DailyForecastDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyForecastDayToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyForecastDay&&(identical(other.date, date) || other.date == date)&&(identical(other.temperatureMin, temperatureMin) || other.temperatureMin == temperatureMin)&&(identical(other.temperatureMax, temperatureMax) || other.temperatureMax == temperatureMax)&&(identical(other.weatherCode, weatherCode) || other.weatherCode == weatherCode)&&(identical(other.humidity, humidity) || other.humidity == humidity)&&(identical(other.windSpeed, windSpeed) || other.windSpeed == windSpeed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,temperatureMin,temperatureMax,weatherCode,humidity,windSpeed);

@override
String toString() {
  return 'DailyForecastDay(date: $date, temperatureMin: $temperatureMin, temperatureMax: $temperatureMax, weatherCode: $weatherCode, humidity: $humidity, windSpeed: $windSpeed)';
}


}

/// @nodoc
abstract mixin class _$DailyForecastDayCopyWith<$Res> implements $DailyForecastDayCopyWith<$Res> {
  factory _$DailyForecastDayCopyWith(_DailyForecastDay value, $Res Function(_DailyForecastDay) _then) = __$DailyForecastDayCopyWithImpl;
@override @useResult
$Res call({
 String date,@JsonKey(name: 'temperature_min') double temperatureMin,@JsonKey(name: 'temperature_max') double temperatureMax,@JsonKey(name: 'weather_code') int weatherCode, double humidity,@JsonKey(name: 'wind_speed') double windSpeed
});




}
/// @nodoc
class __$DailyForecastDayCopyWithImpl<$Res>
    implements _$DailyForecastDayCopyWith<$Res> {
  __$DailyForecastDayCopyWithImpl(this._self, this._then);

  final _DailyForecastDay _self;
  final $Res Function(_DailyForecastDay) _then;

/// Create a copy of DailyForecastDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? temperatureMin = null,Object? temperatureMax = null,Object? weatherCode = null,Object? humidity = null,Object? windSpeed = null,}) {
  return _then(_DailyForecastDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,temperatureMin: null == temperatureMin ? _self.temperatureMin : temperatureMin // ignore: cast_nullable_to_non_nullable
as double,temperatureMax: null == temperatureMax ? _self.temperatureMax : temperatureMax // ignore: cast_nullable_to_non_nullable
as double,weatherCode: null == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as int,humidity: null == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as double,windSpeed: null == windSpeed ? _self.windSpeed : windSpeed // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$DailyForecastResponse {

 List<DailyForecastDay> get daily;
/// Create a copy of DailyForecastResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyForecastResponseCopyWith<DailyForecastResponse> get copyWith => _$DailyForecastResponseCopyWithImpl<DailyForecastResponse>(this as DailyForecastResponse, _$identity);

  /// Serializes this DailyForecastResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyForecastResponse&&const DeepCollectionEquality().equals(other.daily, daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(daily));

@override
String toString() {
  return 'DailyForecastResponse(daily: $daily)';
}


}

/// @nodoc
abstract mixin class $DailyForecastResponseCopyWith<$Res>  {
  factory $DailyForecastResponseCopyWith(DailyForecastResponse value, $Res Function(DailyForecastResponse) _then) = _$DailyForecastResponseCopyWithImpl;
@useResult
$Res call({
 List<DailyForecastDay> daily
});




}
/// @nodoc
class _$DailyForecastResponseCopyWithImpl<$Res>
    implements $DailyForecastResponseCopyWith<$Res> {
  _$DailyForecastResponseCopyWithImpl(this._self, this._then);

  final DailyForecastResponse _self;
  final $Res Function(DailyForecastResponse) _then;

/// Create a copy of DailyForecastResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? daily = null,}) {
  return _then(_self.copyWith(
daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyForecastDay>,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyForecastResponse].
extension DailyForecastResponsePatterns on DailyForecastResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyForecastResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyForecastResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyForecastResponse value)  $default,){
final _that = this;
switch (_that) {
case _DailyForecastResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyForecastResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DailyForecastResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DailyForecastDay> daily)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyForecastResponse() when $default != null:
return $default(_that.daily);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DailyForecastDay> daily)  $default,) {final _that = this;
switch (_that) {
case _DailyForecastResponse():
return $default(_that.daily);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DailyForecastDay> daily)?  $default,) {final _that = this;
switch (_that) {
case _DailyForecastResponse() when $default != null:
return $default(_that.daily);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyForecastResponse implements DailyForecastResponse {
  const _DailyForecastResponse({required final  List<DailyForecastDay> daily}): _daily = daily;
  factory _DailyForecastResponse.fromJson(Map<String, dynamic> json) => _$DailyForecastResponseFromJson(json);

 final  List<DailyForecastDay> _daily;
@override List<DailyForecastDay> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}


/// Create a copy of DailyForecastResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyForecastResponseCopyWith<_DailyForecastResponse> get copyWith => __$DailyForecastResponseCopyWithImpl<_DailyForecastResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyForecastResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyForecastResponse&&const DeepCollectionEquality().equals(other._daily, _daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_daily));

@override
String toString() {
  return 'DailyForecastResponse(daily: $daily)';
}


}

/// @nodoc
abstract mixin class _$DailyForecastResponseCopyWith<$Res> implements $DailyForecastResponseCopyWith<$Res> {
  factory _$DailyForecastResponseCopyWith(_DailyForecastResponse value, $Res Function(_DailyForecastResponse) _then) = __$DailyForecastResponseCopyWithImpl;
@override @useResult
$Res call({
 List<DailyForecastDay> daily
});




}
/// @nodoc
class __$DailyForecastResponseCopyWithImpl<$Res>
    implements _$DailyForecastResponseCopyWith<$Res> {
  __$DailyForecastResponseCopyWithImpl(this._self, this._then);

  final _DailyForecastResponse _self;
  final $Res Function(_DailyForecastResponse) _then;

/// Create a copy of DailyForecastResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? daily = null,}) {
  return _then(_DailyForecastResponse(
daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyForecastDay>,
  ));
}


}

// dart format on
