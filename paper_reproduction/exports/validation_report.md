# Validation Report

Paper: End effects of a bifilar magnetic wiggler

## Summary

Passed: 7
Failed: 0

## Figure 9a flare radius

Passed: True
Detail: `{
	"computed_cm":2.9686874763021116,
	"caption_cm":2.97
}`

## Figure 9b flare radius

Passed: True
Detail: `{
	"computed_cm":4.068687476302111,
	"caption_cm":4.06
}`

## Infinite field shrinks with radius

Passed: True
Detail: `{
	"bOverLambdaSmall":0.5,
	"bOverLambdaLarge":1.0
}`

## Lead termination carries more downstream bias than loop termination

Passed: True
Detail: `{
	"leadMeanAbsBx":0.32769265463287833,
	"loopMeanAbsBx":0.24768764848684302
}`

## Equation 24 exact form matches direct integral

Passed: True
Detail: `{
	"exact":7.899040597586738e-6,
	"integral":7.899040597587161e-6,
	"difference":4.2351647362715017e-19
}`

## Figure 5 style spectrum peaks near expected infinite-wiggler harmonic

Passed: True
Detail: `{
	"peakHarmonic":32,
	"expectedHarmonic":32
}`

## Paper equation ledger is non-empty

Passed: True
Detail: `{
	"equationCount":10
}`
