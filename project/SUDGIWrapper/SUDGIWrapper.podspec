Pod::Spec.new do |s|
  s.name             = 'SUDGIWrapper'
  s.version          = '1.0.0'
  s.summary          = 'GI SDK wrapper and helper built on top of SUDGI.'
  s.description      = <<-DESC
  Wrapper decorators, state models, and lifecycle helper for SUDGI interactive games.
  DESC

  s.homepage         = 'https://sud.tech'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'dev' => 'dev@sud.tech' }
  s.source           = { :path => '.' }
  s.frameworks       = 'Foundation', 'UIKit'
  s.requires_arc     = true

  s.ios.deployment_target = '15.0'
  s.pod_target_xcconfig = { 'PRODUCT_BUNDLE_IDENTIFIER' => 'global.sud.SUDGIWrapper' }

  s.public_header_files = [
    'SUDGIWrapper.h',
    'Decorator/**/*.h',
    'Model/**/*.h',
    'State/**/*.h',
    'Helper/**/*.h'
  ]

  s.source_files = [
    'SUDGIWrapper.h',
    'Decorator/**/*.{h,m}',
    'Model/**/*.{h,m}',
    'State/**/*.{h,m}',
    'Helper/**/*.{h,m}'
  ]

  s.dependency 'MJExtension', '~> 3.4.1'
  s.dependency 'SUDGI'
end
