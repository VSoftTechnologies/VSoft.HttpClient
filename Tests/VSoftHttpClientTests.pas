unit VSoftHttpClientTests;

interface

uses
  DUnitX.TestFramework,
  VSoft.CancellationToken,
  VSoft.HttpClient,
  VSoft.HttpClient.Tests.TlsServer;

type
  //These tests hit live endpoints and are disabled by default - they are kept for
  //manual/integration testing. Enable the [Test] attributes when a server is available.
  [TestFixture]
  TNetworkTests = class
  public
//    [Test]
    procedure TestGet;
//    [Test]
    procedure TestUploadFiles;
//    [Test]
    procedure TestPostForm;
//    [Test]
    procedure TestWithUri;
//    [Test]
    procedure TestResponseStream;
  end;

  //offline tests for the public UrlEncode function.
  [TestFixture]
  TUrlEncodeTests = class
  public
    [Test]
    procedure UnreservedCharsArePassedThrough;
    [Test]
    procedure SpaceIsEncodedAsPlus;
    [Test]
    procedure ReservedCharsArePercentEncoded;
    [Test]
    procedure PlusSignIsPercentEncoded;
    [Test]
    procedure UnicodeIsUtf8PercentEncoded;
    [Test]
    procedure EmptyStringReturnsEmpty;
    [Test]
    procedure HexIsUpperCase;
    [Test]
    procedure MixedStringIsEncoded;
  end;

  //offline tests for the small helper functions in VSoft.HttpClient.
  [TestFixture]
  THelperFunctionTests = class
  public
    [Test]
    procedure HttpMethodToStringReturnsName;
    [Test]
    procedure ClientErrorToStringPrefixesMessage;
    [Test]
    procedure ClientErrorToStringFormatsUnknownCode;
    [Test]
    procedure SecureFailureFlagsToStringDecodesSingleFlag;
    [Test]
    procedure SecureFailureFlagsToStringJoinsMultipleFlags;
    [Test]
    procedure SecureFailureFlagsToStringFormatsUnknownFlag;
  end;

  //offline tests for request building - parameters, query parameters, headers,
  //url segments, body generation and content types. None of these touch the network.
  [TestFixture]
  TRequestTests = class
  public
    [Test]
    procedure GetAppendsParametersToQueryString;
    [Test]
    procedure GetEncodesParameterNameAndValue;
    [Test]
    procedure DuplicateParameterNameOverwrites;
    [Test]
    procedure PostDoesNotPutParametersOnUrl;
    [Test]
    procedure QueryParameterAlwaysOnUrlForPut;
    [Test]
    procedure QueryParameterAndParameterCombineOnGet;
    [Test]
    procedure QueryParameterIsUrlEncoded;
    [Test]
    procedure ParameterEncodeFalseIsNotEncoded;
    [Test]
    procedure ParameterEncodeTrueStillEncodes;
    [Test]
    procedure QueryParameterEncodeFalseIsNotEncoded;
    [Test]
    procedure FormParameterEncodeFalseIsNotEncoded;
    [Test]
    procedure UriQueryStringRoutedToQueryParameters;
    [Test]
    procedure UriQueryStringSurvivesPut;
    [Test]
    procedure UrlSegmentsReplacedOnGet;
    [Test]
    procedure UrlSegmentsReplacedOnPut;
    [Test]
    procedure HeaderIsStored;
    [Test]
    procedure AcceptHelpersSetHeaders;
    [Test]
    procedure ContentTypeWithCharSet;
    [Test]
    procedure ContentTypeWithoutCharSet;
    [Test]
    procedure GetHasNoBody;
    [Test]
    procedure PostWithParametersIsFormUrlEncoded;
    [Test]
    procedure StringBodyIsReturnedAsContent;
    [Test]
    procedure StringBodyTakesPrecedenceOverParameters;
    [Test]
    procedure ContentLengthMatchesBody;
    [Test]
    procedure FluentMethodsReturnSameInstance;
    [Test]
    procedure FollowRedirectsToggles;
    [Test]
    procedure DefaultFollowRedirectsIsTrue;
    [Test]
    procedure StreamBodyIsReturnedAsContent;
    [Test]
    procedure WithBodyReplacesPreviousBody;
    [Test]
    procedure PatchWithParametersIsFormUrlEncoded;
    [Test]
    procedure DeleteWithParametersIsFormUrlEncoded;
    [Test]
    procedure MultipleUrlSegmentsReplaced;
    [Test]
    procedure UrlSegmentReplacementIsCaseInsensitive;
    [Test]
    procedure EmptyParameterValueIsAllowed;
    [Test]
    procedure EmptyQueryParameterValueIsAllowed;
    [Test]
    procedure EmptyUrlSegmentValueReplaces;
    [Test]
    procedure ResourceReflectsCreationPath;
    [Test]
    procedure WillSaveAsFileSetsSaveAsFile;
    [Test]
    procedure AllowHttpDowngradeDefaultsFalse;
    [Test]
    procedure AllowHttpDowngradeToggles;
    [Test]
    procedure TimeoutsInheritClientDefaults;
    [Test]
    procedure TimeoutsAreSettable;
    [Test]
    procedure DefaultHttpMethodIsGet;
  end;

  //offline tests for request building that involve files / multipart form data.
  [TestFixture]
  TRequestFileTests = class
  public
    [Test]
    procedure FileProducesMultipartContentType;
    [Test]
    procedure ParameterBecomesMultipartField;
    [Test]
    procedure QueryParameterIsNotInMultipartBody;
    [Test]
    procedure ForceFormDataWithoutFileIsMultipart;
    [Test]
    procedure DefaultFieldNameIsFileName;
    [Test]
    procedure MultipleFilesAreAllIncluded;
  end;

  //offline tests for the multipart form data generator.
  [TestFixture]
  TMultipartFormDataTests = class
  public
    [Test]
    procedure ContentTypeContainsBoundary;
    [Test]
    procedure BoundaryIsUniquePerInstance;
    [Test]
    procedure AddFieldWritesContentDisposition;
    [Test]
    procedure GenerateAppendsClosingBoundary;
    [Test]
    procedure GenerateRewindsStream;
    [Test]
    procedure AddStreamUsesExplicitContentType;
    [Test]
    procedure AddStreamFallsBackToOctetStream;
    [Test]
    procedure AddStreamLooksUpContentTypeFromFileName;
    [Test]
    procedure AddStreamLookupIsRepeatable;
    [Test]
    procedure AddStreamWithoutFileNameFallsBackToOctetStream;
    [Test]
    procedure MultipleFieldsAreWritten;
    [Test]
    procedure BoundaryStartsWithDashes;
    [Test]
    procedure AddStreamWithoutFileNameOmitsFileName;
  end;

  //offline tests for response parsing.
  [TestFixture]
  TResponseTests = class
  public
    [Test]
    procedure SuccessStatusHasNoErrorMessage;
    [Test]
    procedure FailureStatusSetsErrorMessage;
    [Test]
    procedure IsSuccessBoundaries;
    [Test]
    procedure HeadersAreParsed;
    [Test]
    procedure ContentTypeReadFromHeaders;
    [Test]
    procedure StatusLineIsIgnored;
    [Test]
    procedure ResponseStatusLineWithColonIsNotAHeader;
    [Test]
    procedure ReasonPhraseIsEmptyByDefault;
    [Test]
    procedure WrittenContentReadAsString;
    [Test]
    procedure ContentLengthMatchesWrittenBytes;
    [Test]
    procedure MaxResponseSizeIsEnforced;
    [Test]
    procedure MaxResponseSizeZeroIsUnlimited;
    [Test]
    procedure ContentDispositionParsedFromHeaders;
    [Test]
    procedure FileResponseIsNotStringResponse;
    [Test]
    procedure SaveToWritesFile;
    [Test]
    procedure ConstructorParsesHeaderString;
    [Test]
    procedure ConstructorUsesProvidedErrorMessage;
    [Test]
    procedure ServerErrorStatusMessage;
    [Test]
    procedure TeapotStatusMessage;
    [Test]
    procedure EmptyResponseIsEmptyString;
    [Test]
    procedure SetContentReplacesStream;
    [Test]
    procedure MultipleWritesAccumulate;
    [Test]
    procedure FileNameFromContentDisposition;
    [Test]
    procedure DefaultIsStringResponse;
  end;

  //offline tests for the content-disposition header parser.
  [TestFixture]
  TContentDispositionTests = class
  public
    [Test]
    procedure ParsesDispositionType;
    [Test]
    procedure ParsesFileName;
    [Test]
    procedure HandlesExtendedFileNameParameter;
    [Test]
    procedure ParsesInlineDisposition;
    [Test]
    procedure NoFileNameReturnsEmpty;
  end;

  //offline tests for client and factory configuration.
  [TestFixture]
  TClientTests = class
  public
    [Test]
    procedure FactoryAppliesDefaultTimeouts;
    [Test]
    procedure FactoryDefaultTimeoutsAreOneMinute;
    [Test]
    procedure CreateClientFromUri;
    [Test]
    procedure UserAgentRoundTrips;
    [Test]
    procedure CredentialsRoundTrip;
    [Test]
    procedure ProxySettingsRoundTrip;
    [Test]
    procedure AuthTypeRoundTrips;
    [Test]
    procedure BooleanFlagsRoundTrip;
    [Test]
    procedure MaxResponseSizeRoundTrips;
    [Test]
    procedure TimeoutsRoundTrip;
    [Test]
    procedure SetBaseUriUpdatesBaseUri;
  end;

  //certificate pinning tests. These use loopback servers with self-signed certificates, so they do not need a network.
  [TestFixture]
  TCertificatePinningTests = class
  private
    FCertificate : TTestCertificate;
    FOtherCertificate : TTestCertificate;
    FServer : TLoopbackServer;
    FOtherServer : TLoopbackServer;
    function NewClient(const server : TLoopbackServer; const fingerprints : string) : IHttpClient;
    function NewSecretRequest(const client : IHttpClient) : IHttpRequest;
    procedure AssertGetSucceeds(const client : IHttpClient);
    //sends the request and checks that it fails with a EHttpCertificatePinException
    procedure AssertPinFailure(const client : IHttpClient; const request : IHttpRequest; const expected : string; const actual : string);
    //call this after a request to a server that should have been rejected.
    procedure AssertNothingSent(const server : TLoopbackServer);
    procedure AssertFails(const client : IHttpClient; const request : IHttpRequest; const errorCode : NativeUInt; const token : ICancellationToken = nil);
  public
    [SetupFixture]
    procedure SetupFixture;
    [TearDownFixture]
    procedure TearDownFixture;
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure FingerprintsDefaultToEmpty;
    [Test]
    procedure FingerprintsAreNormalised;
    [Test]
    procedure FingerprintsCanBeCleared;
    [Test]
    procedure MalformedFingerprintsAreRejected;
    [Test]
    procedure RejectedFingerprintsLeaveExistingPin;
    [Test]
    procedure BothHashMethodsMatch;

    [Test]
    procedure MatchingPinSucceeds;
    [Test]
    procedure MatchOnSecondPinSucceeds;
    [Test]
    procedure MismatchedPinRaises;
    [Test]
    procedure MismatchSendsNoRequestBytes;
    [Test]
    procedure MismatchOnPostSendsNoRequestBytes;
    [Test]
    procedure MismatchWinsOverAllowSelfSigned;
    [Test]
    procedure RepeatedMismatchIsReliable;
    [Test]
    procedure ClientIsUsableAfterMismatch;

    [Test]
    procedure LastFingerprintIsSetWhenPinned;
    [Test]
    procedure LastFingerprintIsSetWithoutPinning;
    [Test]
    procedure LastFingerprintIsSetWhenValidationFails;
    [Test]
    procedure LastFingerprintIsClearedByNextRequest;

    [Test]
    procedure KeepAliveRequestIsChecked;
    [Test]
    procedure KeepAliveConnectionIsRejectedWhenPinChanges;
    [Test]
    procedure ReconnectWithOtherCertificateIsRejected;
    [Test]
    procedure RedirectToOtherCertificateIsRejected;
    [Test]
    procedure RedirectToOtherPinnedCertificateSucceeds;
    [Test]
    procedure RedirectToHttpIsRejected;
    [Test]
    procedure HttpIsRejected;

    [Test]
    procedure AuthenticationRetryIsChecked;

    [Test]
    procedure MatchingPinThroughProxySucceeds;
    [Test]
    procedure MatchingPinThroughAuthenticatingProxySucceeds;
    [Test]
    procedure MismatchThroughProxySendsNoRequestBytes;

    [Test]
    procedure CancellationWorksWithPinning;
    [Test]
    procedure TimeoutWorksWithPinning;
    [Test]
    procedure CancellationDuringMismatchSendsNoRequestBytes;
  end;

  //tests for sending a request again with credentials after a 401 or 407 response. These use a loopback server.
  [TestFixture]
  TAuthenticationTests = class
  private
    FServer : TLoopbackServer;
    function NewClient : IHttpClient;
    function NewProxyClient(const uri : string) : IHttpClient;
    procedure AssertLoginFailure(const client : IHttpClient);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure BasicCredentialsAreSentAfter401;
    [Test]
    procedure RetryDoesNotDuplicateHeaders;
    [Test]
    procedure RetrySendsTheBodyAgain;
    [Test]
    procedure RejectedCredentialsFailAfterOneRetry;
    [Test]
    procedure MissingUserNameFailsWithoutRetry;
    [Test]
    procedure Status401IsReturnedWithoutAuthType;
    [Test]
    procedure ClientCanAuthenticateAgain;
    [Test]
    procedure ProxyCredentialsAreSentAgainAfter407;
    [Test]
    procedure RejectedProxyCredentialsFailAfterOneRetry;
    [Test]
    procedure ProxyAndServerCanBothAuthenticate;
    [Test]
    procedure AlternatingRejectionsDoNotLoop;
    [Test]
    procedure ConnectIsRetriedAfter407;
  end;

  //tests for IHttpResponse.ReasonPhrase. These use a plain http loopback server, so the status line can be anything.
  [TestFixture]
  TReasonPhraseTests = class
  private
    FServer : TLoopbackServer;
    function Get : IHttpResponse;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure CustomPhraseOn500;
    [Test]
    procedure StandardPhraseOn200;
    [Test]
    procedure EmptyPhraseWithTrailingSpace;
    [Test]
    procedure EmptyPhraseWithoutTrailingSpace;
    [Test]
    procedure PhraseWithColon;
    [Test]
    procedure LongPhraseIsNotCut;
    [Test]
    procedure PhraseIsFromTheResponseAfterAuthentication;
    [Test]
    procedure EmptyPhraseAfterAuthentication;
    [Test]
    procedure PhraseIsFromTheResponseAfterRedirect;
    [Test]
    procedure Utf8Phrase;
    [Test]
    procedure Latin1Phrase;
  end;

implementation

uses
  WinApi.Windows,
  WinApi.ActiveX,
  System.SysUtils,
  System.StrUtils,
  System.Classes,
  System.IOUtils,
  VSoft.Uri,
  VSoft.WinHttp.Api,
  VSoft.HttpClient.Response,
  VSoft.HttpClient.Headers,
  VSoft.HttpClient.MultipartFormData,
  JsonDataObjects;


//------------------------------------------------------------------------------
// helpers
//------------------------------------------------------------------------------

function StreamToString(const stream : TStream) : string;
var
  ss : TStringStream;
begin
  ss := TStringStream.Create('', TEncoding.UTF8);
  try
    stream.Seek(0, soBeginning);
    if stream.Size > 0 then
      ss.CopyFrom(stream, stream.Size);
    result := ss.DataString;
  finally
    ss.Free;
  end;
end;

function BytesOf(const value : string) : TBytes;
begin
  result := TEncoding.UTF8.GetBytes(value);
end;

//Generate transfers ownership of the stream to the caller, so we must free it.
function GenerateToString(const formData : IMultipartFormDataGenerator) : string;
var
  stream : TStream;
begin
  stream := formData.Generate;
  try
    result := StreamToString(stream);
  finally
    stream.Free;
  end;
end;

function NewTempFileName(const ext : string) : string;
var
  g : TGUID;
begin
  CreateGUID(g);
  result := TPath.Combine(TPath.GetTempPath, GUIDToString(g) + ext);
end;

function WriteTempFile(const content : string; const ext : string) : string;
var
  bytes : TBytes;
  fs : TFileStream;
begin
  result := NewTempFileName(ext);
  bytes := BytesOf(content);
  fs := TFileStream.Create(result, fmCreate);
  try
    if Length(bytes) > 0 then
      fs.WriteBuffer(bytes[0], Length(bytes));
  finally
    fs.Free;
  end;
end;

//create a request without touching the network. The client is never sent a request.
function NewRequest(const resource : string; const method : THttpMethod) : IHttpRequest;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  result := client.CreateRequest(resource);
  result.HttpMethod := method;
end;

//build the assembled url for a request (base uri + resource + query string).
function UrlFor(const request : IHttpRequest) : string;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  result := client.GetRequestUrl(request);
end;


//------------------------------------------------------------------------------
// TNetworkTests
//------------------------------------------------------------------------------

procedure TNetworkTests.TestGet;
var
  client : IHttpClient;
  response : IHttpResponse;
  request : IHttpRequest;
  cancelTokenSource : ICancellationTokenSource;
begin
  cancelTokenSource := TCancellationTokenSourceFactory.Create;
  client := THttpClientFactory.CreateClient('https://delphi.dev');
  request := client.CreateRequest('api/v1/index.json');
  response := client.Get(request, cancelTokenSource.Token);

  if response.StatusCode <> 200 then
    WriteLn(response.ErrorMessage);

  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreNotEqual<integer>(0, response.ContentLength);
  Assert.IsNotEmpty(response.Response, 'response is empty');
end;

procedure TNetworkTests.TestPostForm;
var
  client : IHttpClient;
  response : IHttpResponse;
  request : IHttpRequest;
  cancelTokenSource : ICancellationTokenSource;
begin
  cancelTokenSource := TCancellationTokenSourceFactory.Create;
  client := THttpClientFactory.CreateClient('https://localhost:5001');
  request := client.CreateRequest('/api/v1/package');
  request.WithHeader('X-ApiKey', 'foobar')
         .WithFile('i:\dpmfeed\ADUG.BasicLib-10.1-Win32-1.0.24.dpkg');
  response := client.Put(request, cancelTokenSource.Token);

  if response.StatusCode <> 200 then
    WriteLn(response.ErrorMessage);

  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.Pass;
end;

procedure TNetworkTests.TestResponseStream;
var
  client : IHttpClient;
  response : IHttpResponse;
  request : IHttpRequest;
  cancelTokenSource : ICancellationTokenSource;
  stream : TMemoryStream;
begin
  cancelTokenSource := TCancellationTokenSourceFactory.Create;
  client := THttpClientFactory.CreateClient('https://localhost:5002');
  request := client.CreateRequest('/api/v1/package/VSoft.DUnitX/11.0/Win32/0.3.3/icon');
  response := client.Get(request, cancelTokenSource.Token);

  if response.StatusCode <> 200 then
    WriteLn(response.ErrorMessage);

  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreNotEqual<integer>(0, response.ContentLength);

  stream := TMemoryStream.Create;
  try
    stream.CopyFrom(response.ResponseStream, response.ResponseStream.Size);
    Assert.AreEqual(response.ContentLength, stream.Size);
  finally
    stream.Free;
  end;
end;

procedure TNetworkTests.TestUploadFiles;
begin
  Assert.Pass;
end;

procedure TNetworkTests.TestWithUri;
var
  uri : IUri;
  client : IHttpClient;
  response : IHttpResponse;
  request : IHttpRequest;
  cancelTokenSource : ICancellationTokenSource;
begin
  cancelTokenSource := TCancellationTokenSourceFactory.Create;
  uri := TUriFactory.Parse('https://delphi.dev');
  client := THttpClientFactory.CreateClient(uri);
  request := client.CreateRequest('/api/v1/searchbyids')
    .WithBody('{"compiler": "XE7","platform": "Win32","packageids": [{"id": "Spring4D.Data","version": "2.0.0-rc.2"}]}', TEncoding.UTF8)
    .WithContentType('application/json', 'utf-8');

  response := client.Post(request, cancelTokenSource.Token);
  Assert.AreEqual<integer>(200, response.StatusCode);
end;


//------------------------------------------------------------------------------
// TUrlEncodeTests
//------------------------------------------------------------------------------

procedure TUrlEncodeTests.UnreservedCharsArePassedThrough;
begin
  Assert.AreEqual('abcXYZ0189', UrlEncode('abcXYZ0189'));
  Assert.AreEqual('-_.~', UrlEncode('-_.~'));
end;

procedure TUrlEncodeTests.SpaceIsEncodedAsPlus;
begin
  Assert.AreEqual('a+b+c', UrlEncode('a b c'));
end;

procedure TUrlEncodeTests.ReservedCharsArePercentEncoded;
begin
  Assert.AreEqual('%2F', UrlEncode('/'));
  Assert.AreEqual('%3A', UrlEncode(':'));
  Assert.AreEqual('%3F', UrlEncode('?'));
  Assert.AreEqual('%26', UrlEncode('&'));
  Assert.AreEqual('%3D', UrlEncode('='));
  Assert.AreEqual('%40', UrlEncode('@'));
  Assert.AreEqual('%5B', UrlEncode('['));
  Assert.AreEqual('%5D', UrlEncode(']'));
  Assert.AreEqual('%2C', UrlEncode(','));
end;

procedure TUrlEncodeTests.PlusSignIsPercentEncoded;
begin
  //a literal plus must not collide with the space->plus encoding.
  Assert.AreEqual('%2B', UrlEncode('+'));
end;

procedure TUrlEncodeTests.UnicodeIsUtf8PercentEncoded;
begin
  //é is U+00E9 which is C3 A9 in UTF-8.
  Assert.AreEqual('%C3%A9', UrlEncode(#$00E9));
end;

procedure TUrlEncodeTests.EmptyStringReturnsEmpty;
begin
  Assert.AreEqual('', UrlEncode(''));
end;

procedure TUrlEncodeTests.HexIsUpperCase;
begin
  //tilde stays, but '{' -> %7B (uppercase hex digits)
  Assert.AreEqual('%7B', UrlEncode('{'));
end;

procedure TUrlEncodeTests.MixedStringIsEncoded;
begin
  Assert.AreEqual('name%3DJohn+Doe%26age%3D30', UrlEncode('name=John Doe&age=30'));
end;


//------------------------------------------------------------------------------
// THelperFunctionTests
//------------------------------------------------------------------------------

procedure THelperFunctionTests.HttpMethodToStringReturnsName;
begin
  Assert.AreEqual('GET', HttpMethodToString(THttpMethod.GET));
  Assert.AreEqual('POST', HttpMethodToString(THttpMethod.POST));
  Assert.AreEqual('PUT', HttpMethodToString(THttpMethod.PUT));
  Assert.AreEqual('PATCH', HttpMethodToString(THttpMethod.PATCH));
  Assert.AreEqual('DELETE', HttpMethodToString(THttpMethod.DELETE));
end;

procedure THelperFunctionTests.ClientErrorToStringPrefixesMessage;
begin
  Assert.AreEqual('Sending: Timeout.', ClientErrorToString('Sending', ERROR_WINHTTP_TIMEOUT));
end;

procedure THelperFunctionTests.ClientErrorToStringFormatsUnknownCode;
begin
  Assert.AreEqual('x: Unknown Error 0x000000FE', ClientErrorToString('x', $FE));
end;

procedure THelperFunctionTests.SecureFailureFlagsToStringDecodesSingleFlag;
begin
  Assert.AreEqual('the certificate host name (CN) does not match the requested host',
    SecureFailureFlagsToString(WINHTTP_CALLBACK_STATUS_FLAG_CERT_CN_INVALID));
end;

procedure THelperFunctionTests.SecureFailureFlagsToStringJoinsMultipleFlags;
begin
  //bits are reported in a fixed order (date, then CN) regardless of input order.
  Assert.AreEqual('the certificate is expired or not yet valid; the certificate host name (CN) does not match the requested host',
    SecureFailureFlagsToString(WINHTTP_CALLBACK_STATUS_FLAG_CERT_CN_INVALID or WINHTTP_CALLBACK_STATUS_FLAG_CERT_DATE_INVALID));
end;

procedure THelperFunctionTests.SecureFailureFlagsToStringFormatsUnknownFlag;
begin
  Assert.AreEqual('unknown secure failure (0x00000100)', SecureFailureFlagsToString($100));
end;


//------------------------------------------------------------------------------
// TRequestTests
//------------------------------------------------------------------------------

procedure TRequestTests.GetAppendsParametersToQueryString;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.GET);
  request.WithParameter('a', '1').WithParameter('b', '2');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '?a=1&b=2'), url);
end;

procedure TRequestTests.GetEncodesParameterNameAndValue;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.GET);
  request.WithParameter('q', 'a b&c');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '?q=a+b%26c'), url);
end;

procedure TRequestTests.DuplicateParameterNameOverwrites;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.GET);
  request.WithParameter('a', '1').WithParameter('a', '2');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, 'a=2'), url);
  Assert.IsFalse(ContainsStr(url, 'a=1'), url);
  Assert.AreEqual<integer>(1, request.Parameters.Count);
end;

procedure TRequestTests.PostDoesNotPutParametersOnUrl;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.POST);
  request.WithParameter('a', '1');
  url := UrlFor(request);
  Assert.IsFalse(ContainsStr(url, 'a=1'), url);
end;

procedure TRequestTests.QueryParameterAlwaysOnUrlForPut;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.PUT);
  request.WithParameter('b', '2').WithQueryParameter('a', '1');
  url := UrlFor(request);
  Assert.IsTrue(EndsStr('?a=1', url), 'query parameter not on url : ' + url);
  Assert.IsFalse(ContainsStr(url, 'b=2'), 'WithParameter value leaked onto url : ' + url);
end;

procedure TRequestTests.QueryParameterAndParameterCombineOnGet;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.GET);
  request.WithParameter('p', '1').WithQueryParameter('q', '2');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '?'), url);
  Assert.IsTrue(ContainsStr(url, '&'), url);
  Assert.IsTrue(ContainsStr(url, 'p=1'), url);
  Assert.IsTrue(ContainsStr(url, 'q=2'), url);
end;

procedure TRequestTests.QueryParameterIsUrlEncoded;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.PUT);
  request.WithQueryParameter('versionRange', '[0.0.2,2.0.0]');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, 'versionRange=%5B0.0.2%2C2.0.0%5D'), url);
end;

procedure TRequestTests.ParameterEncodeFalseIsNotEncoded;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.GET);
  request.WithParameter('q', 'a/b', false);
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, 'q=a/b'), url);
  Assert.IsFalse(ContainsStr(url, 'q=a%2Fb'), url);
end;

procedure TRequestTests.ParameterEncodeTrueStillEncodes;
var
  request : IHttpRequest;
  url : string;
begin
  //the default (and an explicit true) still url-encodes the value.
  request := NewRequest('/api/values', THttpMethod.GET);
  request.WithParameter('q', 'a/b', true);
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, 'q=a%2Fb'), url);
end;

procedure TRequestTests.QueryParameterEncodeFalseIsNotEncoded;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values', THttpMethod.PUT);
  request.WithQueryParameter('q', 'a/b', false);
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, 'q=a/b'), url);
  Assert.IsFalse(ContainsStr(url, 'q=a%2Fb'), url);
end;

procedure TRequestTests.FormParameterEncodeFalseIsNotEncoded;
var
  request : IHttpRequest;
  body : string;
begin
  request := NewRequest('/api', THttpMethod.POST);
  request.WithParameter('q', 'a b', false);
  body := StreamToString(request.GetBody);
  Assert.AreEqual('q=a b', body);
end;

procedure TRequestTests.UriQueryStringRoutedToQueryParameters;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api/values?x=1&y=2', THttpMethod.GET);
  Assert.AreEqual<integer>(2, request.QueryParameters.Count);
  Assert.AreEqual<integer>(0, request.Parameters.Count);
end;

procedure TRequestTests.UriQueryStringSurvivesPut;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/values?x=1', THttpMethod.PUT);
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '?x=1'), url);
end;

procedure TRequestTests.UrlSegmentsReplacedOnGet;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/{id}/details', THttpMethod.GET);
  request.AddUrlSegement('id', '42');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '/api/42/details'), url);
  Assert.IsFalse(ContainsStr(url, '{id}'), url);
end;

procedure TRequestTests.UrlSegmentsReplacedOnPut;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/{id}/details', THttpMethod.PUT);
  request.AddUrlSegement('id', '42');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '/api/42/details'), url);
  Assert.IsFalse(ContainsStr(url, '{id}'), url);
end;

procedure TRequestTests.HeaderIsStored;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  request.WithHeader('X-Custom', 'hello');
  Assert.AreEqual('hello', request.Headers.Values['X-Custom']);
end;

procedure TRequestTests.AcceptHelpersSetHeaders;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  request.WithAccept('application/json')
         .WithAcceptEncoding('gzip')
         .WithAcceptCharSet('utf-8')
         .WithAcceptLanguage('en');
  Assert.AreEqual('application/json', request.Accept);
  Assert.AreEqual('gzip', request.AcceptEncoding);
  Assert.AreEqual('utf-8', request.AcceptCharSet);
  Assert.AreEqual('en', request.AcceptLanguage);
end;

procedure TRequestTests.ContentTypeWithCharSet;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.POST);
  request.WithContentType('application/json', 'utf-8');
  Assert.AreEqual('application/json; charset=utf-8', request.ContentType);
end;

procedure TRequestTests.ContentTypeWithoutCharSet;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.POST);
  request.WithContentType('application/json');
  Assert.AreEqual('application/json', request.ContentType);
end;

procedure TRequestTests.GetHasNoBody;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  request.WithParameter('a', '1');
  Assert.IsNull(request.GetBody);
  Assert.AreEqual<Int64>(0, request.ContentLength);
end;

procedure TRequestTests.PostWithParametersIsFormUrlEncoded;
var
  request : IHttpRequest;
  body : string;
begin
  request := NewRequest('/api', THttpMethod.POST);
  request.WithParameter('a', '1').WithParameter('b', 'x y');
  body := StreamToString(request.GetBody);
  Assert.AreEqual('a=1&b=x+y', body);
  Assert.AreEqual('application/x-www-form-urlencoded', request.ContentType);
end;

procedure TRequestTests.StringBodyIsReturnedAsContent;
var
  request : IHttpRequest;
  body : string;
begin
  request := NewRequest('/api', THttpMethod.POST);
  request.WithBody('{"a":1}');
  body := StreamToString(request.GetBody);
  Assert.AreEqual('{"a":1}', body);
end;

procedure TRequestTests.StringBodyTakesPrecedenceOverParameters;
var
  request : IHttpRequest;
  body : string;
begin
  request := NewRequest('/api', THttpMethod.POST);
  request.WithParameter('a', '1').WithBody('raw');
  body := StreamToString(request.GetBody);
  Assert.AreEqual('raw', body);
end;

procedure TRequestTests.ContentLengthMatchesBody;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.POST);
  request.WithBody('hello');
  Assert.AreEqual<Int64>(5, request.ContentLength);
end;

procedure TRequestTests.FluentMethodsReturnSameInstance;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  Assert.IsTrue(request.WithHeader('a', 'b') = request, 'WithHeader did not return self');
  Assert.IsTrue(request.WithParameter('a', 'b') = request, 'WithParameter did not return self');
  Assert.IsTrue(request.WithQueryParameter('a', 'b') = request, 'WithQueryParameter did not return self');
end;

procedure TRequestTests.FollowRedirectsToggles;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  request.WillNotFollowRedirects;
  Assert.IsFalse(request.FollowRedirects);
  request.WillFollowRedirects;
  Assert.IsTrue(request.FollowRedirects);
end;

procedure TRequestTests.DefaultFollowRedirectsIsTrue;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  Assert.IsTrue(request.FollowRedirects);
end;

procedure TRequestTests.StreamBodyIsReturnedAsContent;
var
  request : IHttpRequest;
  source : TStringStream;
  body : string;
begin
  request := NewRequest('/api', THttpMethod.POST);
  //take ownership so the request frees the stream.
  source := TStringStream.Create('streambody', TEncoding.UTF8);
  request.WithBody(source, true);
  body := StreamToString(request.GetBody);
  Assert.AreEqual('streambody', body);
end;

procedure TRequestTests.WithBodyReplacesPreviousBody;
var
  request : IHttpRequest;
  body : string;
begin
  request := NewRequest('/api', THttpMethod.POST);
  request.WithBody('first').WithBody('second');
  body := StreamToString(request.GetBody);
  Assert.AreEqual('second', body);
end;

procedure TRequestTests.PatchWithParametersIsFormUrlEncoded;
var
  request : IHttpRequest;
  body : string;
begin
  request := NewRequest('/api', THttpMethod.PATCH);
  request.WithParameter('a', '1');
  body := StreamToString(request.GetBody);
  Assert.AreEqual('a=1', body);
  Assert.AreEqual('application/x-www-form-urlencoded', request.ContentType);
end;

procedure TRequestTests.DeleteWithParametersIsFormUrlEncoded;
var
  request : IHttpRequest;
  body : string;
begin
  request := NewRequest('/api', THttpMethod.DELETE);
  request.WithParameter('a', '1');
  body := StreamToString(request.GetBody);
  Assert.AreEqual('a=1', body);
end;

procedure TRequestTests.MultipleUrlSegmentsReplaced;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/{group}/{id}/details', THttpMethod.GET);
  request.AddUrlSegement('group', 'users').AddUrlSegement('id', '7');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '/api/users/7/details'), url);
end;

procedure TRequestTests.UrlSegmentReplacementIsCaseInsensitive;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/{ID}/details', THttpMethod.GET);
  request.AddUrlSegement('id', '99');
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '/api/99/details'), url);
end;

procedure TRequestTests.EmptyParameterValueIsAllowed;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api', THttpMethod.GET);
  request.WithParameter('flag', '');
  Assert.AreEqual<integer>(1, request.Parameters.Count);
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '?flag='), url);
end;

procedure TRequestTests.EmptyQueryParameterValueIsAllowed;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api', THttpMethod.PUT);
  request.WithQueryParameter('flag', '');
  Assert.AreEqual<integer>(1, request.QueryParameters.Count);
  url := UrlFor(request);
  Assert.IsTrue(ContainsStr(url, '?flag='), url);
end;

procedure TRequestTests.EmptyUrlSegmentValueReplaces;
var
  request : IHttpRequest;
  url : string;
begin
  request := NewRequest('/api/{x}/y', THttpMethod.GET);
  request.AddUrlSegement('x', '');
  url := UrlFor(request);
  Assert.IsFalse(ContainsStr(url, '{x}'), url);
  Assert.IsTrue(ContainsStr(url, '/api//y'), url);
end;

procedure TRequestTests.ResourceReflectsCreationPath;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api/v1/values', THttpMethod.GET);
  Assert.AreEqual('/api/v1/values', request.Resource);
end;

procedure TRequestTests.WillSaveAsFileSetsSaveAsFile;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  request.WillSaveAsFile('output.bin');
  Assert.AreEqual('output.bin', request.SaveAsFile);
end;

procedure TRequestTests.AllowHttpDowngradeDefaultsFalse;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  Assert.IsFalse(request.AllowHttpDowngrade);
end;

procedure TRequestTests.AllowHttpDowngradeToggles;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  request.AllowHttpDowngrade := true;
  Assert.IsTrue(request.AllowHttpDowngrade);
end;

procedure TRequestTests.TimeoutsInheritClientDefaults;
var
  request : IHttpRequest;
begin
  //the factory sets 1 minute defaults on the client, which the request inherits.
  request := NewRequest('/api', THttpMethod.GET);
  Assert.AreEqual<integer>(60000, request.ConnectionTimeout);
  Assert.AreEqual<integer>(60000, request.SendTimeout);
  Assert.AreEqual<integer>(60000, request.ResponseTimeout);
end;

procedure TRequestTests.TimeoutsAreSettable;
var
  request : IHttpRequest;
begin
  request := NewRequest('/api', THttpMethod.GET);
  request.ConnectionTimeout := 1000;
  request.SendTimeout := 2000;
  request.ResponseTimeout := 3000;
  Assert.AreEqual<integer>(1000, request.ConnectionTimeout);
  Assert.AreEqual<integer>(2000, request.SendTimeout);
  Assert.AreEqual<integer>(3000, request.ResponseTimeout);
end;

procedure TRequestTests.DefaultHttpMethodIsGet;
var
  client : IHttpClient;
  request : IHttpRequest;
begin
  //a freshly created request defaults to GET (the enum's zero value).
  client := THttpClientFactory.CreateClient('https://localhost');
  request := client.CreateRequest('/api');
  Assert.IsTrue(request.HttpMethod = THttpMethod.GET);
end;


//------------------------------------------------------------------------------
// TRequestFileTests
//------------------------------------------------------------------------------

procedure TRequestFileTests.FileProducesMultipartContentType;
var
  request : IHttpRequest;
  tempFile : string;
  body : string;
begin
  tempFile := WriteTempFile('the file content', '.txt');
  try
    request := NewRequest('/api/upload', THttpMethod.POST);
    request.WithFile(tempFile, 'upload', 'text/plain');
    body := StreamToString(request.GetBody);
    Assert.StartsWith('multipart/form-data; boundary=', request.ContentType);
    Assert.IsTrue(ContainsStr(body, 'name="upload"'), body);
    Assert.IsTrue(ContainsStr(body, 'filename="' + ExtractFileName(tempFile) + '"'), body);
    Assert.IsTrue(ContainsStr(body, 'text/plain'), body);
    Assert.IsTrue(ContainsStr(body, 'the file content'), body);
  finally
    TFile.Delete(tempFile);
  end;
end;

procedure TRequestFileTests.ParameterBecomesMultipartField;
var
  request : IHttpRequest;
  tempFile : string;
  body : string;
begin
  tempFile := WriteTempFile('data', '.bin');
  try
    request := NewRequest('/api/upload', THttpMethod.POST);
    request.WithFile(tempFile, 'upload', 'application/octet-stream')
           .WithParameter('foo', 'bar');
    body := StreamToString(request.GetBody);
    Assert.IsTrue(ContainsStr(body, 'name="foo"'), body);
    Assert.IsTrue(ContainsStr(body, 'bar'), body);
  finally
    TFile.Delete(tempFile);
  end;
end;

procedure TRequestFileTests.QueryParameterIsNotInMultipartBody;
var
  request : IHttpRequest;
  tempFile : string;
  body : string;
begin
  tempFile := WriteTempFile('data', '.bin');
  try
    request := NewRequest('/api/upload', THttpMethod.PUT);
    request.WithFile(tempFile, 'upload', 'application/octet-stream')
           .WithQueryParameter('qp', 'shouldNotBeInBody');
    body := StreamToString(request.GetBody);
    Assert.IsFalse(ContainsStr(body, 'name="qp"'), body);
    Assert.IsFalse(ContainsStr(body, 'shouldNotBeInBody'), body);
  finally
    TFile.Delete(tempFile);
  end;
end;

procedure TRequestFileTests.ForceFormDataWithoutFileIsMultipart;
var
  request : IHttpRequest;
  body : string;
begin
  request := NewRequest('/api/upload', THttpMethod.POST);
  request.ForceFormData(true).WithParameter('a', '1');
  body := StreamToString(request.GetBody);
  Assert.StartsWith('multipart/form-data; boundary=', request.ContentType);
  Assert.IsTrue(ContainsStr(body, 'name="a"'), body);
end;

procedure TRequestFileTests.DefaultFieldNameIsFileName;
var
  request : IHttpRequest;
  tempFile : string;
  body : string;
begin
  tempFile := WriteTempFile('data', '.bin');
  try
    request := NewRequest('/api/upload', THttpMethod.POST);
    //no field name supplied - the file name is used as the field name.
    request.WithFile(tempFile);
    body := StreamToString(request.GetBody);
    Assert.IsTrue(ContainsStr(body, 'name="' + ExtractFileName(tempFile) + '"'), body);
  finally
    TFile.Delete(tempFile);
  end;
end;

procedure TRequestFileTests.MultipleFilesAreAllIncluded;
var
  request : IHttpRequest;
  fileA : string;
  fileB : string;
  body : string;
begin
  fileA := WriteTempFile('aaa', '.bin');
  fileB := WriteTempFile('bbb', '.bin');
  try
    request := NewRequest('/api/upload', THttpMethod.POST);
    request.WithFile(fileA, 'first', 'application/octet-stream')
           .WithFile(fileB, 'second', 'application/octet-stream');
    body := StreamToString(request.GetBody);
    Assert.IsTrue(ContainsStr(body, 'name="first"'), body);
    Assert.IsTrue(ContainsStr(body, 'name="second"'), body);
    Assert.IsTrue(ContainsStr(body, 'aaa'), body);
    Assert.IsTrue(ContainsStr(body, 'bbb'), body);
  finally
    TFile.Delete(fileA);
    TFile.Delete(fileB);
  end;
end;


//------------------------------------------------------------------------------
// TMultipartFormDataTests
//------------------------------------------------------------------------------

procedure TMultipartFormDataTests.ContentTypeContainsBoundary;
var
  formData : IMultipartFormDataGenerator;
begin
  formData := TMultipartFormDataFactory.Create;
  Assert.StartsWith('multipart/form-data; boundary=', formData.ContentType);
  Assert.IsTrue(ContainsStr(formData.ContentType, formData.Boundary), formData.ContentType);
end;

procedure TMultipartFormDataTests.BoundaryIsUniquePerInstance;
var
  a : IMultipartFormDataGenerator;
  b : IMultipartFormDataGenerator;
begin
  a := TMultipartFormDataFactory.Create;
  b := TMultipartFormDataFactory.Create;
  Assert.AreNotEqual(a.Boundary, b.Boundary);
end;

procedure TMultipartFormDataTests.AddFieldWritesContentDisposition;
var
  formData : IMultipartFormDataGenerator;
  content : string;
begin
  formData := TMultipartFormDataFactory.Create;
  formData.AddField('name', 'value');
  content := GenerateToString(formData);
  Assert.IsTrue(ContainsStr(content, 'Content-Disposition: form-data; name="name"'), content);
  Assert.IsTrue(ContainsStr(content, 'value'), content);
end;

procedure TMultipartFormDataTests.GenerateAppendsClosingBoundary;
var
  formData : IMultipartFormDataGenerator;
  boundary : string;
  content : string;
begin
  formData := TMultipartFormDataFactory.Create;
  boundary := formData.Boundary;
  formData.AddField('a', 'b');
  content := GenerateToString(formData);
  //the content has a trailing CRLF after the closing boundary, so check it is present
  //rather than that it is the very last thing in the buffer.
  Assert.IsTrue(ContainsStr(content, '--' + boundary + '--'), content);
end;

procedure TMultipartFormDataTests.GenerateRewindsStream;
var
  formData : IMultipartFormDataGenerator;
  stream : TStream;
begin
  formData := TMultipartFormDataFactory.Create;
  formData.AddField('a', 'b');
  stream := formData.Generate;
  try
    Assert.AreEqual<Int64>(0, stream.Position);
  finally
    stream.Free;
  end;
end;

procedure TMultipartFormDataTests.AddStreamUsesExplicitContentType;
var
  formData : IMultipartFormDataGenerator;
  source : TStringStream;
  content : string;
begin
  formData := TMultipartFormDataFactory.Create;
  source := TStringStream.Create('hello', TEncoding.UTF8);
  try
    formData.AddStream('field', source, 'thing.dat', 'application/x-custom');
  finally
    source.Free;
  end;
  content := GenerateToString(formData);
  Assert.IsTrue(ContainsStr(content, 'Content-Type: application/x-custom'), content);
  Assert.IsTrue(ContainsStr(content, 'filename="thing.dat"'), content);
end;

procedure TMultipartFormDataTests.AddStreamFallsBackToOctetStream;
var
  formData : IMultipartFormDataGenerator;
  source : TStringStream;
  content : string;
begin
  formData := TMultipartFormDataFactory.Create;
  source := TStringStream.Create('hello', TEncoding.UTF8);
  try
    //unknown extension and no explicit content type => octet-stream
    formData.AddStream('field', source, 'thing.unknownext12345');
  finally
    source.Free;
  end;
  content := GenerateToString(formData);
  Assert.IsTrue(ContainsStr(content, 'Content-Type: application/octet-stream'), content);
end;

procedure TMultipartFormDataTests.AddStreamLooksUpContentTypeFromFileName;
var
  formData : IMultipartFormDataGenerator;
  source : TStringStream;
  content : string;
begin
  formData := TMultipartFormDataFactory.Create;
  source := TStringStream.Create('hello', TEncoding.UTF8);
  try
    //known extension and no explicit content type => looked up in the mime types (which are loaded on first use)
    formData.AddStream('field', source, 'thing.TXT');
  finally
    source.Free;
  end;
  content := GenerateToString(formData);
  Assert.IsTrue(ContainsStr(content, 'Content-Type: text/plain'), content);
end;

procedure TMultipartFormDataTests.AddStreamLookupIsRepeatable;
var
  formData : IMultipartFormDataGenerator;
  source : TStringStream;
  content : string;
  i : integer;
begin
  //the mime types are only loaded once, subsequent lookups (from any instance) must still work.
  for i := 1 to 3 do
  begin
    formData := TMultipartFormDataFactory.Create;
    source := TStringStream.Create('hello', TEncoding.UTF8);
    try
      formData.AddStream('field', source, 'thing.htm');
    finally
      source.Free;
    end;
    content := GenerateToString(formData);
    Assert.IsTrue(ContainsStr(content, 'Content-Type: text/html'), content);
  end;
end;

procedure TMultipartFormDataTests.AddStreamWithoutFileNameFallsBackToOctetStream;
var
  formData : IMultipartFormDataGenerator;
  source : TStringStream;
  content : string;
begin
  formData := TMultipartFormDataFactory.Create;
  source := TStringStream.Create('hello', TEncoding.UTF8);
  try
    //no file name and no explicit content type => nothing to look up.
    formData.AddStream('field', source);
  finally
    source.Free;
  end;
  content := GenerateToString(formData);
  Assert.IsTrue(ContainsStr(content, 'Content-Type: application/octet-stream'), content);
  Assert.IsFalse(ContainsStr(content, 'filename='), content);
end;

procedure TMultipartFormDataTests.MultipleFieldsAreWritten;
var
  formData : IMultipartFormDataGenerator;
  content : string;
begin
  formData := TMultipartFormDataFactory.Create;
  formData.AddField('first', 'one');
  formData.AddField('second', 'two');
  content := GenerateToString(formData);
  Assert.IsTrue(ContainsStr(content, 'name="first"'), content);
  Assert.IsTrue(ContainsStr(content, 'one'), content);
  Assert.IsTrue(ContainsStr(content, 'name="second"'), content);
  Assert.IsTrue(ContainsStr(content, 'two'), content);
end;

procedure TMultipartFormDataTests.BoundaryStartsWithDashes;
var
  formData : IMultipartFormDataGenerator;
begin
  formData := TMultipartFormDataFactory.Create;
  Assert.StartsWith('-----------', formData.Boundary);
end;

procedure TMultipartFormDataTests.AddStreamWithoutFileNameOmitsFileName;
var
  formData : IMultipartFormDataGenerator;
  source : TStringStream;
  content : string;
begin
  formData := TMultipartFormDataFactory.Create;
  source := TStringStream.Create('hello', TEncoding.UTF8);
  try
    formData.AddStream('field', source, '', 'application/x-custom');
  finally
    source.Free;
  end;
  content := GenerateToString(formData);
  Assert.IsTrue(ContainsStr(content, 'name="field"'), content);
  Assert.IsFalse(ContainsStr(content, 'filename='), content);
end;


//------------------------------------------------------------------------------
// TResponseTests
//------------------------------------------------------------------------------

procedure TResponseTests.SuccessStatusHasNoErrorMessage;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetStatusCode(200);
  Assert.AreEqual<integer>(200, (response as IHttpResponse).StatusCode);
  Assert.AreEqual('', (response as IHttpResponse).ErrorMessage);
end;

procedure TResponseTests.FailureStatusSetsErrorMessage;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetStatusCode(404);
  Assert.AreEqual<integer>(404, (response as IHttpResponse).StatusCode);
  Assert.AreEqual('Not Found', (response as IHttpResponse).ErrorMessage);
end;

procedure TResponseTests.IsSuccessBoundaries;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetStatusCode(299);
  Assert.AreEqual('', (response as IHttpResponse).ErrorMessage, '299 should be success');
  response.SetStatusCode(300);
  Assert.AreNotEqual('', (response as IHttpResponse).ErrorMessage, '300 should not be success');
end;

procedure TResponseTests.HeadersAreParsed;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetHeaders('Content-Type: application/json'#13#10 +
                      'X-Custom: abc'#13#10);
  Assert.AreEqual('application/json', (response as IHttpResponse).Headers.Values['Content-Type']);
  Assert.AreEqual('abc', (response as IHttpResponse).Headers.Values['X-Custom']);
end;

procedure TResponseTests.ContentTypeReadFromHeaders;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetHeaders('Content-Type: text/plain'#13#10);
  Assert.AreEqual('text/plain', (response as IHttpResponse).ContentType);
end;

procedure TResponseTests.StatusLineIsIgnored;
var
  response : IHttpResponseInternal;
begin
  //a request/method echo line should not be parsed as a header.
  response := THttpResponse.Create(0, '', '', '');
  response.SetHeaders('GET /index.html'#13#10 +
                      'Content-Type: text/html'#13#10);
  Assert.AreEqual('text/html', (response as IHttpResponse).ContentType);
  Assert.AreEqual<integer>(-1, (response as IHttpResponse).Headers.IndexOfName('GET /index.html'));
end;

//WINHTTP_QUERY_RAW_HEADERS_CRLF starts with the status line, and a reason phrase can contain ':'.
procedure TResponseTests.ResponseStatusLineWithColonIsNotAHeader;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetHeaders('HTTP/1.1 400 Parameter verification failed: newid'#13#10 +
                      'Content-Type: text/plain'#13#10 +
                      'X-Custom: abc'#13#10#13#10);
  Assert.AreEqual<integer>(2, (response as IHttpResponse).Headers.Count, (response as IHttpResponse).Headers.Text);
  Assert.AreEqual<integer>(-1, (response as IHttpResponse).Headers.IndexOfName('HTTP/1.1 400 Parameter verification failed'));
  Assert.AreEqual('text/plain', (response as IHttpResponse).ContentType);
  Assert.AreEqual('abc', (response as IHttpResponse).Headers.Values['X-Custom']);
end;

procedure TResponseTests.ReasonPhraseIsEmptyByDefault;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(500, '', '', '');
  Assert.AreEqual('', (response as IHttpResponse).ReasonPhrase);
  response.SetReasonPhrase('VM 100 is not running');
  Assert.AreEqual('VM 100 is not running', (response as IHttpResponse).ReasonPhrase);
  //setting the status code does not change it, and the reason phrase does not change ErrorMessage.
  response.SetStatusCode(500);
  Assert.AreEqual('VM 100 is not running', (response as IHttpResponse).ReasonPhrase);
  Assert.AreEqual('Internal Server Error', (response as IHttpResponse).ErrorMessage);
end;

procedure TResponseTests.WrittenContentReadAsString;
var
  response : IHttpResponseInternal;
  bytes : TBytes;
begin
  response := THttpResponse.Create(0, '', '', '');
  bytes := BytesOf('hello world');
  response.WriteBuffer(bytes, Length(bytes));
  response.FinalizeContent;
  Assert.AreEqual('hello world', (response as IHttpResponse).Response);
end;

procedure TResponseTests.ContentLengthMatchesWrittenBytes;
var
  response : IHttpResponseInternal;
  bytes : TBytes;
begin
  response := THttpResponse.Create(0, '', '', '');
  bytes := BytesOf('12345');
  response.WriteBuffer(bytes, Length(bytes));
  response.FinalizeContent;
  Assert.AreEqual<Int64>(5, (response as IHttpResponse).ContentLength);
end;

procedure TResponseTests.MaxResponseSizeIsEnforced;
var
  response : IHttpResponseInternal;
  bytes : TBytes;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetMaxResponseSize(4);
  bytes := BytesOf('too long');
  Assert.WillRaise(
    procedure
    begin
      response.WriteBuffer(bytes, Length(bytes));
    end, EHttpClientException);
end;

procedure TResponseTests.MaxResponseSizeZeroIsUnlimited;
var
  response : IHttpResponseInternal;
  bytes : TBytes;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetMaxResponseSize(0);
  bytes := BytesOf('this can be any length at all');
  response.WriteBuffer(bytes, Length(bytes));
  response.FinalizeContent;
  Assert.AreEqual('this can be any length at all', (response as IHttpResponse).Response);
end;

procedure TResponseTests.ContentDispositionParsedFromHeaders;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetHeaders('Content-Disposition: attachment; filename=test.dpkg'#13#10);
  Assert.IsNotNull((response as IHttpResponse).ContentDisposition);
  Assert.AreEqual('test.dpkg', (response as IHttpResponse).ContentDisposition.FileName);
end;

procedure TResponseTests.FileResponseIsNotStringResponse;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetHeaders('Content-Disposition: attachment; filename=test.dpkg'#13#10);
  Assert.IsFalse((response as IHttpResponse).IsStringResponse);
end;

procedure TResponseTests.SaveToWritesFile;
var
  response : IHttpResponseInternal;
  bytes : TBytes;
  savedBytes : TBytes;
  folder : string;
  savedFile : string;
begin
  response := THttpResponse.Create(0, '', '', '');
  bytes := BytesOf('payload');
  response.WriteBuffer(bytes, Length(bytes));
  response.FinalizeContent;

  folder := TPath.Combine(TPath.GetTempPath, 'vsoft_httpclient_test');
  savedFile := TPath.Combine(folder, 'out.bin');
  try
    (response as IHttpResponse).SaveTo(folder, 'out.bin');
    Assert.IsTrue(TFile.Exists(savedFile), savedFile);
    //read the raw bytes back - TFile.ReadAllText with an explicit encoding strips a
    //preamble-length prefix even when the file has no BOM, so compare bytes directly.
    savedBytes := TFile.ReadAllBytes(savedFile);
    Assert.AreEqual<integer>(Length(bytes), Length(savedBytes));
    Assert.AreEqual('payload', TEncoding.UTF8.GetString(savedBytes));
  finally
    if TFile.Exists(savedFile) then
      TFile.Delete(savedFile);
    if TDirectory.Exists(folder) then
      TDirectory.Delete(folder, true);
  end;
end;

procedure TResponseTests.ConstructorParsesHeaderString;
var
  response : IHttpResponse;
begin
  //the constructor accepts a raw header block and parses it into the headers list.
  response := THttpResponse.Create(200, '', 'Content-Type: application/json'#13#10, '');
  Assert.AreEqual('application/json', (response as IHttpResponse).ContentType);
end;

procedure TResponseTests.ConstructorUsesProvidedErrorMessage;
var
  response : IHttpResponse;
begin
  response := THttpResponse.Create(500, 'custom error', '', '');
  Assert.AreEqual('custom error', (response as IHttpResponse).ErrorMessage);
end;

procedure TResponseTests.ServerErrorStatusMessage;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetStatusCode(500);
  Assert.AreEqual('Internal Server Error', (response as IHttpResponse).ErrorMessage);
end;

procedure TResponseTests.TeapotStatusMessage;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetStatusCode(418);
  Assert.AreEqual('I''m a teapot', (response as IHttpResponse).ErrorMessage);
end;

procedure TResponseTests.EmptyResponseIsEmptyString;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.FinalizeContent;
  Assert.AreEqual('', (response as IHttpResponse).Response);
end;

procedure TResponseTests.SetContentReplacesStream;
var
  response : IHttpResponseInternal;
  source : TStringStream;
begin
  response := THttpResponse.Create(0, '', '', '');
  source := TStringStream.Create('abc', TEncoding.UTF8);
  try
    //SetContent copies from the source's current position, so rewind first.
    source.Position := 0;
    response.SetContent(source);
  finally
    source.Free;
  end;
  Assert.AreEqual('abc', (response as IHttpResponse).Response);
end;

procedure TResponseTests.MultipleWritesAccumulate;
var
  response : IHttpResponseInternal;
  first : TBytes;
  second : TBytes;
begin
  response := THttpResponse.Create(0, '', '', '');
  first := BytesOf('foo');
  second := BytesOf('bar');
  response.WriteBuffer(first, Length(first));
  response.WriteBuffer(second, Length(second));
  response.FinalizeContent;
  Assert.AreEqual('foobar', (response as IHttpResponse).Response);
  Assert.AreEqual<Int64>(6, (response as IHttpResponse).ContentLength);
end;

procedure TResponseTests.FileNameFromContentDisposition;
var
  response : IHttpResponseInternal;
begin
  response := THttpResponse.Create(0, '', '', '');
  response.SetHeaders('Content-Disposition: attachment; filename=download.zip'#13#10);
  Assert.AreEqual('download.zip', (response as IHttpResponse).GetFileName);
end;

procedure TResponseTests.DefaultIsStringResponse;
var
  response : IHttpResponseInternal;
begin
  //with no content-disposition, a response is assumed to be a string response.
  response := THttpResponse.Create(0, '', '', '');
  Assert.IsTrue((response as IHttpResponse).IsStringResponse);
end;


//------------------------------------------------------------------------------
// TContentDispositionTests
//------------------------------------------------------------------------------

procedure TContentDispositionTests.ParsesDispositionType;
var
  cd : IContentDisposition;
begin
  cd := TContentDisposition.Create('attachment; filename=test.dpkg');
  Assert.AreEqual('attachment', cd.DispositionType);
end;

procedure TContentDispositionTests.ParsesFileName;
var
  cd : IContentDisposition;
begin
  cd := TContentDisposition.Create('attachment; filename=test.dpkg');
  Assert.AreEqual('test.dpkg', cd.FileName);
end;

procedure TContentDispositionTests.HandlesExtendedFileNameParameter;
var
  cd : IContentDisposition;
begin
  cd := TContentDisposition.Create('attachment; filename=test.dpkg; filename*=UTF-8''''test.dpkg');
  Assert.AreEqual('test.dpkg', cd.FileName);
end;

procedure TContentDispositionTests.ParsesInlineDisposition;
var
  cd : IContentDisposition;
begin
  cd := TContentDisposition.Create('inline; filename=preview.png');
  Assert.AreEqual('inline', cd.DispositionType);
  Assert.AreEqual('preview.png', cd.FileName);
end;

procedure TContentDispositionTests.NoFileNameReturnsEmpty;
var
  cd : IContentDisposition;
begin
  cd := TContentDisposition.Create('attachment');
  Assert.AreEqual('attachment', cd.DispositionType);
  Assert.AreEqual('', cd.FileName);
end;


//------------------------------------------------------------------------------
// TClientTests
//------------------------------------------------------------------------------

procedure TClientTests.FactoryAppliesDefaultTimeouts;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  Assert.AreEqual<integer>(THttpClientFactory.DefaultConnectionTimeout, client.ConnectionTimeout);
  Assert.AreEqual<integer>(THttpClientFactory.DefaultSendTimeout, client.SendTimeout);
  Assert.AreEqual<integer>(THttpClientFactory.DefaultResponseTimeout, client.ResponseTimeout);
end;

procedure TClientTests.FactoryDefaultTimeoutsAreOneMinute;
begin
  Assert.AreEqual<integer>(60000, THttpClientFactory.DefaultConnectionTimeout);
  Assert.AreEqual<integer>(60000, THttpClientFactory.DefaultSendTimeout);
  Assert.AreEqual<integer>(60000, THttpClientFactory.DefaultResponseTimeout);
end;

procedure TClientTests.CreateClientFromUri;
var
  uri : IUri;
  client : IHttpClient;
begin
  uri := TUriFactory.Parse('https://example.com:9000');
  client := THttpClientFactory.CreateClient(uri);
  Assert.IsTrue(ContainsStr(client.BaseUri, 'example.com'), client.BaseUri);
end;

procedure TClientTests.UserAgentRoundTrips;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.UserAgent := 'MyAgent/1.0';
  Assert.AreEqual('MyAgent/1.0', client.UserAgent);
end;

procedure TClientTests.CredentialsRoundTrip;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.UserName := 'alice';
  client.Password := 'secret';
  Assert.AreEqual('alice', client.UserName);
  Assert.AreEqual('secret', client.Password);
end;

procedure TClientTests.ProxySettingsRoundTrip;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.ProxyUrl := 'http://proxy:8080';
  client.ProxyUserName := 'bob';
  client.ProxyPassword := 'pwd';
  client.ProxyBypass := 'localhost';
  Assert.AreEqual('http://proxy:8080', client.ProxyUrl);
  Assert.AreEqual('bob', client.ProxyUserName);
  Assert.AreEqual('pwd', client.ProxyPassword);
  Assert.AreEqual('localhost', client.ProxyBypass);
end;

procedure TClientTests.AuthTypeRoundTrips;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.AuthType := THttpAuthType.Basic;
  Assert.IsTrue(client.AuthType = THttpAuthType.Basic);
end;

procedure TClientTests.BooleanFlagsRoundTrip;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.UseHttp2 := true;
  client.EnableTLS1_3 := true;
  client.EnableCertificateRevocationCheck := true;
  client.AllowSelfSignedCertificates := true;
  Assert.IsTrue(client.UseHttp2, 'UseHttp2');
  Assert.IsTrue(client.EnableTLS1_3, 'EnableTLS1_3');
  Assert.IsTrue(client.EnableCertificateRevocationCheck, 'EnableCertificateRevocationCheck');
  Assert.IsTrue(client.AllowSelfSignedCertificates, 'AllowSelfSignedCertificates');
end;

procedure TClientTests.MaxResponseSizeRoundTrips;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.MaxResponseSize := 1048576;
  Assert.AreEqual<Int64>(1048576, client.MaxResponseSize);
end;

procedure TClientTests.TimeoutsRoundTrip;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.ConnectionTimeout := 1111;
  client.SendTimeout := 2222;
  client.ResponseTimeout := 3333;
  Assert.AreEqual<integer>(1111, client.ConnectionTimeout);
  Assert.AreEqual<integer>(2222, client.SendTimeout);
  Assert.AreEqual<integer>(3333, client.ResponseTimeout);
end;

procedure TClientTests.SetBaseUriUpdatesBaseUri;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.BaseUri := 'https://example.org';
  Assert.IsTrue(ContainsStr(client.BaseUri, 'example.org'), client.BaseUri);
end;


//------------------------------------------------------------------------------
// TCertificatePinningTests
//------------------------------------------------------------------------------

const
  cSecret = 'PVEAPIToken=user@pam!test=super-secret';

type
  TCancelThread = class(TThread)
  private
    FServer : TLoopbackServer;
    FSource : ICancellationTokenSource;
    FCancelOnHandshake : boolean;
  protected
    procedure Execute;override;
  end;

procedure TCancelThread.Execute;
var
  start : Cardinal;
begin
  if FCancelOnHandshake then
  begin
    //no sleep, so that this is as close as possible to the client checking the certificate.
    start := GetTickCount;
    while (FServer.HandshakeCount = 0) and (GetTickCount - start < 5000) do
      ;
  end
  else
    FServer.WaitForRequests(1);
  FSource.Cancel;
end;

procedure TCertificatePinningTests.SetupFixture;
begin
  FCertificate := TTestCertificate.Create('127.0.0.1');
  FOtherCertificate := TTestCertificate.Create('other');
end;

procedure TCertificatePinningTests.TearDownFixture;
begin
  FreeAndNil(FCertificate);
  FreeAndNil(FOtherCertificate);
end;

procedure TCertificatePinningTests.Setup;
begin
  FServer := TLoopbackServer.Create(FCertificate);
  FOtherServer := TLoopbackServer.Create(FOtherCertificate);
end;

procedure TCertificatePinningTests.TearDown;
begin
  FreeAndNil(FServer);
  FreeAndNil(FOtherServer);
end;

function TCertificatePinningTests.NewClient(const server: TLoopbackServer; const fingerprints: string): IHttpClient;
begin
  result := THttpClientFactory.CreateClient(server.BaseUri);
  result.ConnectionTimeout := 10000;
  result.SendTimeout := 10000;
  result.ResponseTimeout := 10000;
  result.CertificateFingerprints := fingerprints;
end;

function TCertificatePinningTests.NewSecretRequest(const client: IHttpClient): IHttpRequest;
begin
  result := client.CreateRequest('/api2/json/version').WithHeader('Authorization', cSecret);
end;

procedure TCertificatePinningTests.AssertGetSucceeds(const client: IHttpClient);
var
  response : IHttpResponse;
begin
  response := client.Get(NewSecretRequest(client));
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual('ok', response.Response);
end;

procedure TCertificatePinningTests.AssertPinFailure(const client: IHttpClient; const request: IHttpRequest; const expected, actual: string);
var
  raised : boolean;
begin
  raised := false;
  try
    client.Send(request);
  except
    on E : EHttpCertificatePinException do
    begin
      raised := true;
      Assert.AreEqual(expected, E.ExpectedFingerprints, 'ExpectedFingerprints');
      Assert.AreEqual(actual, E.ActualFingerprint, 'ActualFingerprint');
      Assert.IsTrue(E.ErrorCode = ERROR_WINHTTP_SECURE_FAILURE, 'ErrorCode');
      Assert.IsTrue(ContainsStr(E.Message, StringReplace(expected, ';', ' or ', [rfReplaceAll])), E.Message);
      Assert.IsTrue(ContainsStr(E.Message, actual) or (actual = ''), E.Message);
    end;
  end;
  Assert.IsTrue(raised, 'EHttpCertificatePinException was not raised');
end;

procedure TCertificatePinningTests.AssertNothingSent(const server: TLoopbackServer);
begin
  Assert.IsTrue(server.WaitForFinishedConnections(1), 'the client did not close the connection');
  //without a completed handshake there would be no proof that the client had the chance to send anything.
  Assert.AreEqual<integer>(1, server.HandshakeCount, 'handshakes');
  Assert.AreEqual('', server.PlainReceived, 'decrypted bytes received by the server');
  Assert.IsFalse(server.ReceivedApplicationData, 'the server received application data');
end;

procedure TCertificatePinningTests.AssertFails(const client: IHttpClient; const request: IHttpRequest; const errorCode: NativeUInt; const token: ICancellationToken);
var
  raised : boolean;
begin
  raised := false;
  try
    client.Send(request, token);
  except
    on E : EHttpClientException do
    begin
      raised := true;
      Assert.AreEqual<NativeUInt>(errorCode, E.ErrorCode, E.Message);
    end;
  end;
  Assert.IsTrue(raised, 'EHttpClientException was not raised');
end;

procedure TCertificatePinningTests.FingerprintsDefaultToEmpty;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  Assert.AreEqual('', client.CertificateFingerprints);
  Assert.AreEqual('', client.LastServerCertificateFingerprint);
end;

procedure TCertificatePinningTests.FingerprintsAreNormalised;
var
  client : IHttpClient;
  plain : string;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  plain := StringReplace(FCertificate.Fingerprint, ':', '', [rfReplaceAll]);

  client.CertificateFingerprints := FCertificate.Fingerprint;
  Assert.AreEqual(FCertificate.Fingerprint, client.CertificateFingerprints, 'as is');
  client.CertificateFingerprints := LowerCase(FCertificate.Fingerprint);
  Assert.AreEqual(FCertificate.Fingerprint, client.CertificateFingerprints, 'lower case');
  client.CertificateFingerprints := plain;
  Assert.AreEqual(FCertificate.Fingerprint, client.CertificateFingerprints, 'no colons');
  client.CertificateFingerprints := ' ' + StringReplace(FCertificate.Fingerprint, ':', ' ', [rfReplaceAll]) + ' ';
  Assert.AreEqual(FCertificate.Fingerprint, client.CertificateFingerprints, 'spaces');
  client.CertificateFingerprints := StringReplace(FCertificate.Fingerprint, ':', '-', [rfReplaceAll]);
  Assert.AreEqual(FCertificate.Fingerprint, client.CertificateFingerprints, 'hyphens');
  client.CertificateFingerprints := plain + ' ; ' + LowerCase(FOtherCertificate.Fingerprint) + ';';
  Assert.AreEqual(FCertificate.Fingerprint + ';' + FOtherCertificate.Fingerprint, client.CertificateFingerprints, 'two');
end;

procedure TCertificatePinningTests.FingerprintsCanBeCleared;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.CertificateFingerprints := FCertificate.Fingerprint;
  client.CertificateFingerprints := '';
  Assert.AreEqual('', client.CertificateFingerprints);
end;

procedure TCertificatePinningTests.MalformedFingerprintsAreRejected;
var
  client : IHttpClient;
  good : string;

  procedure CheckRejected(const value : string; const description : string);
  var
    raised : boolean;
  begin
    raised := false;
    try
      client.CertificateFingerprints := value;
    except
      on E : EArgumentException do
        raised := true;
    end;
    Assert.IsTrue(raised, description);
  end;

begin
  client := THttpClientFactory.CreateClient('https://localhost');
  good := FCertificate.Fingerprint;
  CheckRejected('nonsense', 'not hex');
  CheckRejected(Copy(good, 1, Length(good) - 1), 'one digit short');
  CheckRejected(good + 'A', 'one digit long');
  CheckRejected('G' + Copy(good, 2, MaxInt), 'invalid digit');
  CheckRejected('AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD', 'SHA-1');
  CheckRejected(good + ';nonsense', 'second is malformed');
  CheckRejected(good + ',' + good, 'wrong separator');
  //these must not be mistaken for an empty value, that would silently turn pinning off.
  CheckRejected(' ', 'blank');
  CheckRejected(';', 'separator only');
  CheckRejected(':', 'colon only');
end;

procedure TCertificatePinningTests.RejectedFingerprintsLeaveExistingPin;
var
  client : IHttpClient;
begin
  client := THttpClientFactory.CreateClient('https://localhost');
  client.CertificateFingerprints := FCertificate.Fingerprint;
  try
    client.CertificateFingerprints := FOtherCertificate.Fingerprint + ';nonsense';
  except
    on E : EArgumentException do
      ;//expected
  end;
  Assert.AreEqual(FCertificate.Fingerprint, client.CertificateFingerprints);
end;

procedure TCertificatePinningTests.BothHashMethodsMatch;

  function ToFingerprint(const hash : TBytes) : string;
  var
    i : integer;
  begin
    result := '';
    for i := 0 to Length(hash) - 1 do
      result := result + ':' + IntToHex(hash[i], 2);
    System.Delete(result, 1, 1);
  end;

var
  hash : TBytes;
begin
  Assert.IsTrue(TryGetCertificateHashProperty(FCertificate.Context, hash), 'property');
  Assert.AreEqual(FCertificate.Fingerprint, ToFingerprint(hash), 'property');
  Assert.IsTrue(TryHashEncodedCertificate(FCertificate.Context, hash), 'encoded');
  Assert.AreEqual(FCertificate.Fingerprint, ToFingerprint(hash), 'encoded');
end;

procedure TCertificatePinningTests.MatchingPinSucceeds;
begin
  FServer.Start;
  AssertGetSucceeds(NewClient(FServer, FCertificate.Fingerprint));
  Assert.IsTrue(ContainsStr(FServer.PlainReceived, 'Authorization: ' + cSecret), FServer.PlainReceived);
end;

procedure TCertificatePinningTests.MatchOnSecondPinSucceeds;
begin
  FServer.Start;
  AssertGetSucceeds(NewClient(FServer, FOtherCertificate.Fingerprint + ';' + FCertificate.Fingerprint));
end;

procedure TCertificatePinningTests.MismatchedPinRaises;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, FOtherCertificate.Fingerprint);
  AssertPinFailure(client, NewSecretRequest(client), FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
end;

procedure TCertificatePinningTests.MismatchSendsNoRequestBytes;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, FOtherCertificate.Fingerprint);
  AssertPinFailure(client, NewSecretRequest(client), FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
  AssertNothingSent(FServer);
end;

procedure TCertificatePinningTests.MismatchOnPostSendsNoRequestBytes;
var
  client : IHttpClient;
  request : IHttpRequest;
begin
  FServer.Start;
  client := NewClient(FServer, FOtherCertificate.Fingerprint);
  request := NewSecretRequest(client).WithBody('password=secret');
  request.HttpMethod := THttpMethod.POST;
  AssertPinFailure(client, request, FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
  AssertNothingSent(FServer);
end;

procedure TCertificatePinningTests.MismatchWinsOverAllowSelfSigned;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, FOtherCertificate.Fingerprint);
  client.AllowSelfSignedCertificates := true;
  AssertPinFailure(client, NewSecretRequest(client), FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
  AssertNothingSent(FServer);
end;

//new client and server each time, the client is freed as soon as the request has failed. This is to catch races
//between the winhttp callbacks and the end of the request.
procedure TCertificatePinningTests.RepeatedMismatchIsReliable;
var
  client : IHttpClient;
  server : TLoopbackServer;
  i : integer;
begin
  for i := 1 to 30 do
  begin
    server := TLoopbackServer.Create(FCertificate);
    try
      server.Start;
      client := NewClient(server, FOtherCertificate.Fingerprint);
      AssertPinFailure(client, NewSecretRequest(client), FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
      client := nil;
      AssertNothingSent(server);
    finally
      server.Free;
    end;
  end;
end;

procedure TCertificatePinningTests.ClientIsUsableAfterMismatch;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, FOtherCertificate.Fingerprint);
  AssertPinFailure(client, NewSecretRequest(client), FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
  client.CertificateFingerprints := client.LastServerCertificateFingerprint;
  AssertGetSucceeds(client);
end;

procedure TCertificatePinningTests.LastFingerprintIsSetWhenPinned;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  AssertGetSucceeds(client);
  Assert.AreEqual(FCertificate.Fingerprint, client.LastServerCertificateFingerprint, 'match');

  client.CertificateFingerprints := FOtherCertificate.Fingerprint;
  AssertPinFailure(client, NewSecretRequest(client), FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
  Assert.AreEqual(FCertificate.Fingerprint, client.LastServerCertificateFingerprint, 'mismatch');
end;

procedure TCertificatePinningTests.LastFingerprintIsSetWithoutPinning;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, '');
  client.AllowSelfSignedCertificates := true;
  AssertGetSucceeds(client);
  Assert.AreEqual(FCertificate.Fingerprint, client.LastServerCertificateFingerprint);
end;

procedure TCertificatePinningTests.LastFingerprintIsSetWhenValidationFails;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, '');
  AssertFails(client, NewSecretRequest(client), ERROR_WINHTTP_SECURE_FAILURE);
  Assert.AreEqual(FCertificate.Fingerprint, client.LastServerCertificateFingerprint);
  AssertNothingSent(FServer);
end;

procedure TCertificatePinningTests.LastFingerprintIsClearedByNextRequest;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  AssertGetSucceeds(client);
  Assert.AreEqual(FCertificate.Fingerprint, client.LastServerCertificateFingerprint);
  //nothing is listening on the port now, so there is no certificate
  FServer.Stop;
  AssertFails(client, NewSecretRequest(client), ERROR_WINHTTP_CANNOT_CONNECT);
  Assert.AreEqual('', client.LastServerCertificateFingerprint);
end;

procedure TCertificatePinningTests.KeepAliveRequestIsChecked;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  AssertGetSucceeds(client);
  AssertGetSucceeds(client);
  Assert.AreEqual(FCertificate.Fingerprint, client.LastServerCertificateFingerprint);
  Assert.AreEqual<integer>(2, FServer.RequestCount, 'requests');
  Assert.AreEqual<integer>(1, FServer.ConnectionCount, 'the connection was not reused');
end;

procedure TCertificatePinningTests.KeepAliveConnectionIsRejectedWhenPinChanges;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  AssertGetSucceeds(client);
  client.CertificateFingerprints := FOtherCertificate.Fingerprint;
  AssertPinFailure(client, NewSecretRequest(client), FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
  Assert.IsTrue(FServer.WaitForFinishedConnections(1), 'the client did not close the connection');
  Assert.AreEqual<integer>(1, FServer.RequestCount, 'requests');
  Assert.AreEqual<integer>(1, FServer.ConnectionCount, 'the connection was not reused');
end;

//a match on one connection must not carry over to the next one. The server says that it will close the connection,
//otherwise winhttp might try to reuse it before it notices that it is closed.
procedure TCertificatePinningTests.ReconnectWithOtherCertificateIsRejected;
var
  client : IHttpClient;
begin
  FServer.QueueResponse('HTTP/1.1 200 OK'#13#10'Connection: close'#13#10'Content-Length: 2'#13#10#13#10'ok');
  FServer.DropAfterResponse := true;
  FServer.NextCertificate := FOtherCertificate;
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  AssertGetSucceeds(client);
  AssertPinFailure(client, NewSecretRequest(client), FCertificate.Fingerprint, FOtherCertificate.Fingerprint);
  Assert.IsTrue(FServer.WaitForFinishedConnections(2), 'the client did not close the connection');
  Assert.AreEqual<integer>(1, FServer.RequestCount, 'requests');
end;

procedure TCertificatePinningTests.RedirectToOtherCertificateIsRejected;
var
  client : IHttpClient;
begin
  FOtherServer.Start;
  FServer.RedirectTo := FOtherServer.BaseUri + '/stolen';
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  AssertPinFailure(client, NewSecretRequest(client), FCertificate.Fingerprint, FOtherCertificate.Fingerprint);
  Assert.AreEqual<integer>(1, FServer.RequestCount, 'requests to the pinned server');
  AssertNothingSent(FOtherServer);
end;

procedure TCertificatePinningTests.RedirectToOtherPinnedCertificateSucceeds;
var
  client : IHttpClient;
begin
  FOtherServer.Start;
  FServer.RedirectTo := FOtherServer.BaseUri + '/moved';
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint + ';' + FOtherCertificate.Fingerprint);
  AssertGetSucceeds(client);
  Assert.AreEqual<integer>(1, FOtherServer.RequestCount);
  Assert.AreEqual(FOtherCertificate.Fingerprint, client.LastServerCertificateFingerprint);
end;

//there is no certificate to check on a http connection, so it can't satisfy the pin.
procedure TCertificatePinningTests.RedirectToHttpIsRejected;
var
  client : IHttpClient;
  request : IHttpRequest;
  httpServer : TLoopbackServer;
begin
  httpServer := TLoopbackServer.Create(nil);
  try
    httpServer.Start;
    FServer.RedirectTo := httpServer.BaseUri + '/stolen';
    FServer.Start;
    client := NewClient(FServer, FCertificate.Fingerprint);
    request := NewSecretRequest(client);
    request.AllowHttpDowngrade := true;
    AssertPinFailure(client, request, FCertificate.Fingerprint, '');
    Assert.IsTrue(httpServer.WaitForFinishedConnections(1), 'the client did not close the connection');
    Assert.AreEqual('', httpServer.PlainReceived);
  finally
    httpServer.Free;
  end;
end;

procedure TCertificatePinningTests.HttpIsRejected;
var
  client : IHttpClient;
  httpServer : TLoopbackServer;
begin
  httpServer := TLoopbackServer.Create(nil);
  try
    httpServer.Start;
    client := NewClient(httpServer, FCertificate.Fingerprint);
    AssertPinFailure(client, NewSecretRequest(client), FCertificate.Fingerprint, '');
    Assert.AreEqual('', httpServer.PlainReceived);

    //and http still works when there is no pin
    client.CertificateFingerprints := '';
    AssertGetSucceeds(client);
    Assert.AreEqual('', client.LastServerCertificateFingerprint);
  finally
    httpServer.Free;
  end;
end;

//the retry with the credentials is sent from inside a winhttp callback, here it needs a new connection.
procedure TCertificatePinningTests.AuthenticationRetryIsChecked;
var
  client : IHttpClient;
begin
  FServer.QueueResponse('HTTP/1.1 401 Unauthorized'#13#10'WWW-Authenticate: Basic realm="test"'#13#10 +
                        'Connection: close'#13#10'Content-Length: 0'#13#10#13#10);
  FServer.DropAfterResponse := true;
  FServer.NextCertificate := FOtherCertificate;
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  client.AuthType := THttpAuthType.Basic;
  client.UserName := 'user';
  client.Password := 'password';
  AssertPinFailure(client, client.CreateRequest('/'), FCertificate.Fingerprint, FOtherCertificate.Fingerprint);
  Assert.IsTrue(FServer.WaitForFinishedConnections(2), 'the client did not close the connection');
  Assert.AreEqual<integer>(2, FServer.HandshakeCount, 'handshakes');
  Assert.AreEqual<integer>(1, FServer.RequestCount, 'requests');
  Assert.IsFalse(ContainsStr(FServer.PlainReceived, 'Basic '), FServer.PlainReceived);
end;

procedure TCertificatePinningTests.MatchingPinThroughProxySucceeds;
var
  client : IHttpClient;
begin
  FServer.ActAsProxy := true;
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  client.BaseUri := 'https://pinned.test';
  client.ProxyUrl := '127.0.0.1:' + IntToStr(FServer.Port);
  AssertGetSucceeds(client);
  Assert.IsTrue(ContainsStr(FServer.ConnectReceived, 'CONNECT pinned.test:443'), FServer.ConnectReceived);
  Assert.IsFalse(ContainsStr(FServer.ConnectReceived, cSecret), FServer.ConnectReceived);
end;

procedure TCertificatePinningTests.MatchingPinThroughAuthenticatingProxySucceeds;
var
  client : IHttpClient;
begin
  FServer.ActAsProxy := true;
  FServer.ProxyNeedsAuth := true;
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  client.BaseUri := 'https://pinned.test';
  client.ProxyUrl := '127.0.0.1:' + IntToStr(FServer.Port);
  client.ProxyUserName := 'proxyuser';
  client.ProxyPassword := 'proxypassword';
  AssertGetSucceeds(client);
  Assert.IsFalse(ContainsStr(FServer.ConnectReceived, cSecret), FServer.ConnectReceived);
end;

procedure TCertificatePinningTests.MismatchThroughProxySendsNoRequestBytes;
var
  client : IHttpClient;
begin
  FServer.ActAsProxy := true;
  FServer.Start;
  client := NewClient(FServer, FOtherCertificate.Fingerprint);
  client.BaseUri := 'https://pinned.test';
  client.ProxyUrl := '127.0.0.1:' + IntToStr(FServer.Port);
  AssertPinFailure(client, NewSecretRequest(client), FOtherCertificate.Fingerprint, FCertificate.Fingerprint);
  Assert.IsTrue(FServer.WaitForFinishedConnections(1), 'the client did not close the connection');
  Assert.AreEqual<integer>(1, FServer.HandshakeCount, 'handshakes');
  Assert.AreEqual('', FServer.PlainReceived);
  Assert.IsFalse(ContainsStr(FServer.ConnectReceived, cSecret), FServer.ConnectReceived);
end;

procedure TCertificatePinningTests.CancellationWorksWithPinning;
var
  client : IHttpClient;
  source : ICancellationTokenSource;
  cancelThread : TCancelThread;
begin
  FServer.NeverRespond := true;
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  source := TCancellationTokenSourceFactory.Create;
  cancelThread := TCancelThread.Create(true);
  try
    cancelThread.FServer := FServer;
    cancelThread.FSource := source;
    cancelThread.Start;
    AssertFails(client, NewSecretRequest(client), ERROR_WINHTTP_OPERATION_CANCELLED, source.Token);
  finally
    cancelThread.WaitFor;
    cancelThread.Free;
  end;
  Assert.AreEqual<integer>(1, FServer.RequestCount, 'requests');
end;

procedure TCertificatePinningTests.TimeoutWorksWithPinning;
var
  client : IHttpClient;
begin
  FServer.NeverRespond := true;
  FServer.Start;
  client := NewClient(FServer, FCertificate.Fingerprint);
  client.ResponseTimeout := 500;
  AssertFails(client, NewSecretRequest(client), ERROR_WINHTTP_TIMEOUT);
end;

//Send closes the request because of the cancellation while the callback is closing it because of the mismatch. Either
//can win, but the request must not be sent.
procedure TCertificatePinningTests.CancellationDuringMismatchSendsNoRequestBytes;
var
  client : IHttpClient;
  server : TLoopbackServer;
  source : ICancellationTokenSource;
  cancelThread : TCancelThread;
  raised : boolean;
  i : integer;
begin
  for i := 1 to 30 do
  begin
    server := TLoopbackServer.Create(FCertificate);
    try
      server.Start;
      client := NewClient(server, FOtherCertificate.Fingerprint);
      source := TCancellationTokenSourceFactory.Create;
      cancelThread := TCancelThread.Create(true);
      try
        cancelThread.FServer := server;
        cancelThread.FSource := source;
        cancelThread.FCancelOnHandshake := true;
        cancelThread.Start;
        raised := false;
        try
          client.Send(NewSecretRequest(client), source.Token);
        except
          on E : EHttpCertificatePinException do
            raised := true;
          on E : EHttpClientException do
            raised := E.ErrorCode = ERROR_WINHTTP_OPERATION_CANCELLED;
        end;
        client := nil;
      finally
        cancelThread.WaitFor;
        cancelThread.Free;
      end;
      Assert.IsTrue(raised, 'the request should have failed or been cancelled');
      AssertNothingSent(server);
    finally
      server.Free;
    end;
  end;
end;


//------------------------------------------------------------------------------
// TAuthenticationTests
//------------------------------------------------------------------------------

const
  //has a body, to check that it does not end up in the final response.
  c401Response = 'HTTP/1.1 401 Unauthorized'#13#10'WWW-Authenticate: Basic realm="test"'#13#10'Content-Length: 6'#13#10#13#10'denied';
  c407Response = 'HTTP/1.1 407 Proxy Authentication Required'#13#10'Proxy-Authenticate: Basic realm="test"'#13#10'Content-Length: 6'#13#10#13#10'denied';
  cServerCredentials = 'Authorization: Basic dXNlcjpwYXNzd29yZA=='; //user:password
  cProxyCredentials = 'Proxy-Authorization: Basic cHJveHk6c2VjcmV0'; //proxy:secret

function CountStr(const subString, value : string) : integer;
var
  position : integer;
begin
  result := 0;
  position := Pos(subString, value);
  while position > 0 do
  begin
    Inc(result);
    position := PosEx(subString, value, position + Length(subString));
  end;
end;

procedure TAuthenticationTests.Setup;
begin
  FServer := TLoopbackServer.Create(nil);
end;

procedure TAuthenticationTests.TearDown;
begin
  FreeAndNil(FServer);
end;

function TAuthenticationTests.NewClient: IHttpClient;
begin
  result := THttpClientFactory.CreateClient(FServer.BaseUri);
  result.ResponseTimeout := 10000;
  result.AuthType := THttpAuthType.Basic;
  result.UserName := 'user';
  result.Password := 'password';
end;

//the server is the proxy, and answers as though it was the target too.
function TAuthenticationTests.NewProxyClient(const uri : string): IHttpClient;
begin
  result := THttpClientFactory.CreateClient(uri);
  result.ResponseTimeout := 10000;
  result.ProxyUrl := '127.0.0.1:' + IntToStr(FServer.Port);
  result.ProxyUserName := 'proxy';
  result.ProxyPassword := 'secret';
end;

procedure TAuthenticationTests.AssertLoginFailure(const client: IHttpClient);
var
  raised : boolean;
begin
  raised := false;
  try
    client.Get(client.CreateRequest('/test'));
  except
    on E : EHttpClientException do
    begin
      raised := true;
      Assert.AreEqual<NativeUInt>(ERROR_WINHTTP_LOGIN_FAILURE, E.ErrorCode, E.Message);
    end;
  end;
  Assert.IsTrue(raised, 'EHttpClientException was not raised');
end;

procedure TAuthenticationTests.BasicCredentialsAreSentAfter401;
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  FServer.QueueResponse(c401Response);
  FServer.Start;
  client := NewClient;
  response := client.Get(client.CreateRequest('/test'));
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual('ok', response.Response);
  Assert.AreEqual<integer>(2, FServer.RequestCount);
  Assert.AreEqual<integer>(1, CountStr(cServerCredentials, FServer.PlainReceived), FServer.PlainReceived);
end;

procedure TAuthenticationTests.RetryDoesNotDuplicateHeaders;
var
  client : IHttpClient;
begin
  FServer.QueueResponse(c401Response);
  FServer.Start;
  client := NewClient;
  client.Get(client.CreateRequest('/test').WithHeader('X-Test', 'marker').WithAccept('application/json'));
  Assert.AreEqual<integer>(2, FServer.RequestCount);
  //once in each request
  Assert.AreEqual<integer>(2, CountStr('marker', FServer.PlainReceived), FServer.PlainReceived);
  Assert.AreEqual<integer>(2, CountStr('application/json', FServer.PlainReceived), FServer.PlainReceived);
end;

procedure TAuthenticationTests.RetrySendsTheBodyAgain;
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  FServer.QueueResponse(c401Response);
  FServer.Start;
  client := NewClient;
  response := client.Post(client.CreateRequest('/test').WithBody('the-body'));
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual<integer>(2, FServer.RequestCount);
  Assert.AreEqual<integer>(2, CountStr(#13#10#13#10'the-body', FServer.PlainReceived), FServer.PlainReceived);
end;

procedure TAuthenticationTests.RejectedCredentialsFailAfterOneRetry;
var
  i : integer;
begin
  for i := 1 to 10 do
    FServer.QueueResponse(c401Response);
  FServer.Start;
  AssertLoginFailure(NewClient);
  Assert.AreEqual<integer>(2, FServer.RequestCount);
end;

procedure TAuthenticationTests.MissingUserNameFailsWithoutRetry;
var
  client : IHttpClient;
begin
  FServer.QueueResponse(c401Response);
  FServer.Start;
  client := NewClient;
  client.UserName := '';
  AssertLoginFailure(client);
  Assert.AreEqual<integer>(1, FServer.RequestCount);
end;

procedure TAuthenticationTests.Status401IsReturnedWithoutAuthType;
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  FServer.QueueResponse(c401Response);
  FServer.Start;
  client := NewClient;
  client.AuthType := THttpAuthType.None;
  response := client.Get(client.CreateRequest('/test'));
  Assert.AreEqual<integer>(401, response.StatusCode);
  Assert.AreEqual('denied', response.Response);
  Assert.AreEqual<integer>(1, FServer.RequestCount);
end;

//the retry is once for each request, not once for each client.
procedure TAuthenticationTests.ClientCanAuthenticateAgain;
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  FServer.QueueResponse(c401Response);
  FServer.QueueResponse('HTTP/1.1 200 OK'#13#10'Content-Length: 2'#13#10#13#10'ok');
  FServer.QueueResponse(c401Response);
  FServer.Start;
  client := NewClient;
  client.Get(client.CreateRequest('/test'));
  response := client.Get(client.CreateRequest('/test'));
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual<integer>(4, FServer.RequestCount);
end;

procedure TAuthenticationTests.ProxyCredentialsAreSentAgainAfter407;
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  FServer.QueueResponse(c407Response);
  FServer.Start;
  client := NewProxyClient('http://target.test');
  response := client.Get(client.CreateRequest('/test').WithHeader('X-Test', 'marker'));
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual('ok', response.Response);
  Assert.AreEqual<integer>(2, FServer.RequestCount);
  Assert.IsTrue(ContainsStr(FServer.PlainReceived, cProxyCredentials), FServer.PlainReceived);
  Assert.AreEqual<integer>(2, CountStr('marker', FServer.PlainReceived), FServer.PlainReceived);
end;

procedure TAuthenticationTests.RejectedProxyCredentialsFailAfterOneRetry;
var
  i : integer;
begin
  for i := 1 to 10 do
    FServer.QueueResponse(c407Response);
  FServer.Start;
  AssertLoginFailure(NewProxyClient('http://target.test'));
  Assert.AreEqual<integer>(2, FServer.RequestCount);
end;

procedure TAuthenticationTests.ProxyAndServerCanBothAuthenticate;
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  FServer.QueueResponse(c407Response);
  FServer.QueueResponse(c401Response);
  FServer.Start;
  client := NewProxyClient('http://target.test');
  client.AuthType := THttpAuthType.Basic;
  client.UserName := 'user';
  client.Password := 'password';
  response := client.Get(client.CreateRequest('/test'));
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual<integer>(3, FServer.RequestCount);
  Assert.IsTrue(ContainsStr(FServer.PlainReceived, cServerCredentials), FServer.PlainReceived);
end;

procedure TAuthenticationTests.AlternatingRejectionsDoNotLoop;
var
  client : IHttpClient;
  i : integer;
begin
  for i := 1 to 10 do
  begin
    FServer.QueueResponse(c407Response);
    FServer.QueueResponse(c401Response);
  end;
  FServer.Start;
  client := NewProxyClient('http://target.test');
  client.AuthType := THttpAuthType.Basic;
  client.UserName := 'user';
  client.Password := 'password';
  AssertLoginFailure(client);
  Assert.AreEqual<integer>(3, FServer.RequestCount);
end;

//https through a proxy that refuses the first CONNECT, so the 407 arrives before there is a TLS session.
procedure TAuthenticationTests.ConnectIsRetriedAfter407;
var
  client : IHttpClient;
  response : IHttpResponse;
  certificate : TTestCertificate;
  server : TLoopbackServer;
begin
  certificate := TTestCertificate.Create('target.test');
  try
    server := TLoopbackServer.Create(certificate);
    try
      server.ActAsProxy := true;
      server.ProxyRejectFirst := true;
      server.Start;
      client := NewProxyClient('https://target.test');
      client.ProxyUrl := '127.0.0.1:' + IntToStr(server.Port);
      client.CertificateFingerprints := certificate.Fingerprint;
      response := client.Get(client.CreateRequest('/test'));
      Assert.AreEqual<integer>(200, response.StatusCode);
      Assert.AreEqual<integer>(2, CountStr('CONNECT ', server.ConnectReceived), server.ConnectReceived);
      Assert.AreEqual<integer>(1, server.RequestCount);
    finally
      server.Free;
    end;
  finally
    certificate.Free;
  end;
end;

//------------------------------------------------------------------------------
// TReasonPhraseTests
//------------------------------------------------------------------------------

//shows each code unit of a string in hex, so a failure message shows what WinHTTP returned.
function CodeUnits(const value : string) : string;
var
  i : integer;
begin
  result := '';
  for i := 1 to Length(value) do
    result := result + IntToHex(Ord(value[i]), 4) + ' ';
end;

procedure TReasonPhraseTests.Setup;
begin
  FServer := TLoopbackServer.Create(nil);
end;

procedure TReasonPhraseTests.TearDown;
begin
  FreeAndNil(FServer);
end;

function TReasonPhraseTests.Get: IHttpResponse;
var
  client : IHttpClient;
begin
  FServer.Start;
  client := THttpClientFactory.CreateClient(FServer.BaseUri);
  client.ResponseTimeout := 10000;
  result := client.Get(client.CreateRequest('/test'));
end;

procedure TReasonPhraseTests.CustomPhraseOn500;
var
  response : IHttpResponse;
begin
  FServer.QueueResponse('HTTP/1.1 500 VM 100 is not running'#13#10'Content-Length: 13'#13#10#13#10'{"data":null}');
  response := Get;
  Assert.AreEqual<integer>(500, response.StatusCode);
  Assert.AreEqual('VM 100 is not running', response.ReasonPhrase);
  //ErrorMessage still comes from the table.
  Assert.AreEqual('Internal Server Error', response.ErrorMessage);
  Assert.AreEqual('{"data":null}', response.Response);
end;

procedure TReasonPhraseTests.StandardPhraseOn200;
var
  response : IHttpResponse;
begin
  response := Get; //the server's default response is 200 OK
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual('OK', response.ReasonPhrase);
  Assert.AreEqual('', response.ErrorMessage);
  Assert.AreEqual('ok', response.Response);
end;

procedure TReasonPhraseTests.EmptyPhraseWithTrailingSpace;
var
  response : IHttpResponse;
begin
  FServer.QueueResponse('HTTP/1.1 500 '#13#10'Content-Length: 4'#13#10#13#10'body');
  response := Get;
  Assert.AreEqual<integer>(500, response.StatusCode);
  Assert.AreEqual('', response.ReasonPhrase, CodeUnits(response.ReasonPhrase));
  Assert.AreEqual('Internal Server Error', response.ErrorMessage);
  Assert.AreEqual('body', response.Response);
end;

procedure TReasonPhraseTests.EmptyPhraseWithoutTrailingSpace;
var
  response : IHttpResponse;
begin
  FServer.QueueResponse('HTTP/1.1 500'#13#10'Content-Length: 4'#13#10#13#10'body');
  response := Get;
  Assert.AreEqual<integer>(500, response.StatusCode);
  Assert.AreEqual('', response.ReasonPhrase, CodeUnits(response.ReasonPhrase));
  Assert.AreEqual('Internal Server Error', response.ErrorMessage);
  Assert.AreEqual('body', response.Response);
end;

procedure TReasonPhraseTests.PhraseWithColon;
var
  response : IHttpResponse;
begin
  FServer.QueueResponse('HTTP/1.1 400 Parameter verification failed: newid'#13#10 +
                        'Content-Type: application/json'#13#10 +
                        'X-Test: abc'#13#10 +
                        'Content-Length: 13'#13#10#13#10'{"data":null}');
  response := Get;
  Assert.AreEqual<integer>(400, response.StatusCode);
  Assert.AreEqual('Parameter verification failed: newid', response.ReasonPhrase);
  Assert.AreEqual<integer>(-1, response.Headers.IndexOfName('HTTP/1.1 400 Parameter verification failed'), response.Headers.Text);
  Assert.AreEqual<integer>(3, response.Headers.Count, response.Headers.Text);
  Assert.AreEqual('application/json', response.ContentType);
  Assert.AreEqual('abc', response.Headers.Values['X-Test']);
  Assert.AreEqual('13', response.Headers.Values['Content-Length']);
end;

procedure TReasonPhraseTests.LongPhraseIsNotCut;
var
  response : IHttpResponse;
  phrase : string;
  i : integer;
begin
  phrase := 'Start';
  for i := 1 to 99 do
    phrase := phrase + Format(' word%.5d', [i]); //10 characters each
  phrase := phrase + ' End';
  Assert.AreEqual<integer>(999, Length(phrase));
  FServer.QueueResponse('HTTP/1.1 500 ' + AnsiString(phrase) + #13#10'Content-Length: 0'#13#10#13#10);
  response := Get;
  Assert.AreEqual<integer>(500, response.StatusCode);
  Assert.AreEqual<integer>(Length(phrase), Length(response.ReasonPhrase));
  Assert.AreEqual(phrase, response.ReasonPhrase);
end;

//the same response object is used for the 401 and the retry, so the 401 phrase must not stay.
procedure TReasonPhraseTests.PhraseIsFromTheResponseAfterAuthentication;
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  FServer.QueueResponse('HTTP/1.1 401 Go away'#13#10'WWW-Authenticate: Basic realm="test"'#13#10'Content-Length: 6'#13#10#13#10'denied');
  FServer.QueueResponse('HTTP/1.1 200 All good'#13#10'Content-Length: 2'#13#10#13#10'ok');
  FServer.Start;
  client := THttpClientFactory.CreateClient(FServer.BaseUri);
  client.ResponseTimeout := 10000;
  client.AuthType := THttpAuthType.Basic;
  client.UserName := 'user';
  client.Password := 'password';
  response := client.Get(client.CreateRequest('/test'));
  Assert.AreEqual<integer>(2, FServer.RequestCount);
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual('All good', response.ReasonPhrase);
  Assert.AreEqual('', response.ErrorMessage);
end;

//the final response has no phrase, so the phrase of the 401 must be replaced with ''.
procedure TReasonPhraseTests.EmptyPhraseAfterAuthentication;
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  FServer.QueueResponse('HTTP/1.1 401 Go away'#13#10'WWW-Authenticate: Basic realm="test"'#13#10'Content-Length: 6'#13#10#13#10'denied');
  FServer.QueueResponse('HTTP/1.1 200'#13#10'Content-Length: 2'#13#10#13#10'ok');
  FServer.Start;
  client := THttpClientFactory.CreateClient(FServer.BaseUri);
  client.ResponseTimeout := 10000;
  client.AuthType := THttpAuthType.Basic;
  client.UserName := 'user';
  client.Password := 'password';
  response := client.Get(client.CreateRequest('/test'));
  Assert.AreEqual<integer>(2, FServer.RequestCount);
  Assert.AreEqual<integer>(200, response.StatusCode);
  Assert.AreEqual('', response.ReasonPhrase, CodeUnits(response.ReasonPhrase));
end;

//WinHTTP follows the redirect itself. The phrase is from the final response.
procedure TReasonPhraseTests.PhraseIsFromTheResponseAfterRedirect;
var
  response : IHttpResponse;
begin
  FServer.QueueResponse('HTTP/1.1 302 Moved somewhere else'#13#10'Location: /final'#13#10'Content-Length: 0'#13#10#13#10);
  FServer.QueueResponse('HTTP/1.1 503 Final answer'#13#10'Content-Length: 0'#13#10#13#10);
  response := Get;
  Assert.AreEqual<integer>(2, FServer.RequestCount);
  Assert.IsTrue(ContainsStr(FServer.PlainReceived, 'GET /final '), FServer.PlainReceived);
  Assert.AreEqual<integer>(503, response.StatusCode);
  Assert.AreEqual('Final answer', response.ReasonPhrase);
end;

//decodes the bytes with the process ANSI code page, without failing on invalid bytes.
function DecodeWithAnsiCodePage(const value : AnsiString) : string;
var
  len : integer;
begin
  result := '';
  if value = '' then
    exit;
  len := MultiByteToWideChar(CP_ACP, 0, PAnsiChar(value), Length(value), nil, 0);
  SetLength(result, len);
  MultiByteToWideChar(CP_ACP, 0, PAnsiChar(value), Length(value), PWideChar(result), len);
end;

//The next two tests show what WinHTTP does with bytes above 127 in the reason phrase. Measured on Windows 11:
//WinHTTP decodes the status line with the process ANSI code page (CP_ACP), not as UTF-8, and invalid bytes become
//U+FFFD. With ACP 65001 (the "Use Unicode UTF-8" option) UTF-8 text is correct and ISO-8859-1 text is not. With ACP
//1252 it is the other way round. The library does not convert the value.

//G r o-umlaut sharp-s e, as UTF-8. Built from byte values so that no code page conversion changes them.
procedure TReasonPhraseTests.Utf8Phrase;
var
  response : IHttpResponse;
  utf8Phrase : AnsiString;
  info : string;
begin
  utf8Phrase := AnsiString('Gr') + AnsiChar($C3) + AnsiChar($B6) + AnsiChar($C3) + AnsiChar($9F) + AnsiString('e');
  FServer.QueueResponse('HTTP/1.1 500 ' + utf8Phrase + #13#10'Content-Length: 0'#13#10#13#10);
  response := Get;
  info := CodeUnits(response.ReasonPhrase) + 'ACP=' + IntToStr(GetACP);
  Assert.AreEqual<integer>(500, response.StatusCode);
  Assert.AreEqual(DecodeWithAnsiCodePage(utf8Phrase), response.ReasonPhrase, info);
  if GetACP = CP_UTF8 then
    Assert.AreEqual('Gr' + #$00F6 + #$00DF + 'e', response.ReasonPhrase, info)
  else if GetACP = 1252 then
    Assert.AreEqual('Gr' + #$00C3 + #$00B6 + #$00C3 + #$0178 + 'e', response.ReasonPhrase, info);
end;

//the same text as ISO-8859-1 bytes, which are not valid UTF-8.
procedure TReasonPhraseTests.Latin1Phrase;
var
  response : IHttpResponse;
  latin1Phrase : AnsiString;
  info : string;
begin
  latin1Phrase := AnsiString('Gr') + AnsiChar($F6) + AnsiChar($DF) + AnsiString('e');
  FServer.QueueResponse('HTTP/1.1 500 ' + latin1Phrase + #13#10'Content-Length: 0'#13#10#13#10);
  response := Get;
  info := CodeUnits(response.ReasonPhrase) + 'ACP=' + IntToStr(GetACP);
  Assert.AreEqual<integer>(500, response.StatusCode);
  Assert.AreEqual(DecodeWithAnsiCodePage(latin1Phrase), response.ReasonPhrase, info);
  if GetACP = CP_UTF8 then
    Assert.AreEqual('Gr' + #$FFFD + #$FFFD + 'e', response.ReasonPhrase, info)
  else if GetACP = 1252 then
    Assert.AreEqual('Gr' + #$00F6 + #$00DF + 'e', response.ReasonPhrase, info);
end;

initialization
  TDUnitX.RegisterTestFixture(TNetworkTests);
  TDUnitX.RegisterTestFixture(TUrlEncodeTests);
  TDUnitX.RegisterTestFixture(THelperFunctionTests);
  TDUnitX.RegisterTestFixture(TRequestTests);
  TDUnitX.RegisterTestFixture(TRequestFileTests);
  TDUnitX.RegisterTestFixture(TMultipartFormDataTests);
  TDUnitX.RegisterTestFixture(TResponseTests);
  TDUnitX.RegisterTestFixture(TContentDispositionTests);
  TDUnitX.RegisterTestFixture(TClientTests);
  TDUnitX.RegisterTestFixture(TCertificatePinningTests);
  TDUnitX.RegisterTestFixture(TAuthenticationTests);
  TDUnitX.RegisterTestFixture(TReasonPhraseTests);
  CoInitializeEx(nil, COINIT_APARTMENTTHREADED); //needed for winhttp.
end.
