unit VSoft.HttpClient;

interface

uses
  System.Classes,
  System.SysUtils,
  System.Typinfo,
  WinAPI.Windows,
  VSoft.CancellationToken,
  VSoft.Uri;


{$IFDEF CONDITIONALEXPRESSIONS}  //Started being defined with D2009
   {$IF CompilerVersion < 23.0} // Before RAD Studio XE2
      {$DEFINE UNSUPPORTED_COMPILER_VERSION}
   {$IFEND}
  {$IF CompilerVersion > 24.0 } //XE4 or later
    {$LEGACYIFEND ON}
  {$IFEND}
{$ELSE}
  {$DEFINE UNSUPPORTED_COMPILER_VERSION}
{$ENDIF}



type
  THttpAuthType = (None, Basic, NegotiateOrNtlm);
  THttpMethod = (GET,POST, PUT, PATCH, DELETE);

//Interfaces are declared with {$M+} so that they have method RTTI. This allows them
//to be mocked (eg with Delphi.Mocks) in consumer unit tests. The region is closed off
//with {$M-} before the first class declaration below, so that no class in this unit
//(or descending from one) gets published section RTTI it doesn't need.
{$M+}
type
  IContentDisposition = interface
  ['{BC849CF0-F39F-4258-9964-C6A48FC9F0C2}']
    function GetDispositionType : string;
    function GetFileName : string;

    property DispositionType : string read GetDispositionType;
    property FileName : string read GetFileName;
  end;

  IHttpResponse = interface
  ['{CAF07179-6432-4AFA-8157-CC8DE8600EA9}']
    function GetContentType : string;
    function GetResponseStream : TStream;
    function GetResponse : string;
    function GetStatusCode : integer;
    function GetHeaders : TStrings;
    function GetIsStringResponse : boolean;
    function GetFileName : string;
    function GetContentLength : Int64;
    function GetContentDisposition : IContentDisposition;
    function GetErrorMessage : string;
    function GetReasonPhrase : string;
    procedure SaveTo(const folderName :string; const fileName : string = '');

    //common Response headers
    property ContentType : string read GetContentType;
    property ContentLength : Int64 read GetContentLength;
    property ContentDisposition : IContentDisposition read GetContentDisposition;
    //the standard text for the status code, from a fixed table, eg 'Internal Server Error'. It is '' for a 2xx status.
    //It is not the text the server sent - see ReasonPhrase for that.
    property ErrorMessage : string read GetErrorMessage;
    //the reason phrase from the status line, exactly as the server sent it, eg 'VM 100 is not running' from
    //'HTTP/1.1 500 VM 100 is not running'. It is '' when the server sent none: HTTP/2 has no reason phrase, and an
    //HTTP/1.1 server can leave it empty. It is never filled in from the table that ErrorMessage uses.
    property ReasonPhrase : string read GetReasonPhrase;

    property ResponseStream : TStream read GetResponseStream;
    property Response : string read GetResponse;
    property StatusCode : integer read GetStatusCode;
    property Headers : TStrings read GetHeaders;
    //returns true if the contenttype indicates a textual response.
    property IsStringResponse : boolean read GetIsStringResponse;
  end;

  IHttpRequest = interface
  ['{6F143FFA-3F48-44C5-8462-4D8DF5B041BB}']
    function GetHeaders : TStrings;
    function GetParameters : TStrings;
    function GetQueryParameters : TStrings;
    function GetUrlSegments : TStrings;

    function GetContentType: string;
    function GetAccept: string;
    function GetAcceptCharSet: string;
    function GetAcceptEncoding: string;
    function GetAcceptLanguage: string;
    function GetFollowRedirects : boolean;
    function GetAllowHttpDowngrade : boolean;
    function GetHttpMethod : THttpMethod;
    function GetSaveAsFile : string;
    function GetResource : string;

    function GetConnectionTimeout : integer;
    function GetSendTimeout : integer;
    function GetResponseTimeout : integer;

    procedure SetAccept(const value: string);
    procedure SetAcceptCharSet(const value: string);
    procedure SetAcceptEncoding(const value: string);
    procedure SetAcceptLanguage(const value: string);
    procedure SetContentType(const value: string);
    procedure SetFollowRedirects(value : boolean);
    procedure SetAllowHttpDowngrade(value : boolean);
    procedure SetHttpMethod(value : THttpMethod);
    procedure SetSaveAsFile(const value : string);
    procedure SetResource(const value : string);

    procedure SetConnectionTimeout(value : integer);
    procedure SetSendTimeout(value : integer);
    procedure SetResponseTimeout(value : integer);
    function GetContentLength : Int64;
    //todo - these should not be on the interface
    function GetBody : TStream;
    function GetCharSet : string;


    //configure
    function WithAccept(const value : string) : IHttpRequest;
    function WithAcceptEncoding(const value : string) : IHttpRequest;
    function WithAcceptCharSet(const value : string) : IHttpRequest;
    function WithAcceptLanguage(const value : string) : IHttpRequest;
    function WithContentType(const value : string; const charSet : string = '') : IHttpRequest;

    function WithHeader(const name : string; const value : string) : IHttpRequest;

    function WithBody(const value : string; const encoding : TEncoding = nil) : IHttpRequest;overload;
    function WithBody(const value : TStream; const takeOwnership : boolean;  const encoding : TEncoding = nil) : IHttpRequest;overload;


    // Replaces {placeholder} values in the Resource
    function AddUrlSegement(const name : string; const value : string) : IHttpRequest;

    //borrowed from restsharp doco - we will replciate it's behaviour
    //This behaves differently based on the method. If you execute a GET call,
    //AddParameter will append the parameters to the querystring in the form url?name1=value1&name2=value2
    //On a POST or PUT Requests, it depends on whether or not you have files attached to a Request.
    //If not, the Parameters will be sent as the body of the request in the form name1=value1&name2=value2.
    //Also, the request will be sent as application/x-www-form-urlencoded.
    //In both cases, name and value will automatically be url-encoded.
    //When encode is true (the default) the value is url-encoded when the request is assembled.
    //Pass encode = false when the value is already encoded (or must be sent verbatim).
    function WithParameter(const name : string; const value : string; const encode : boolean = true) : IHttpRequest;

    //Unlike WithParameter, query parameters are ALWAYS appended to the url query string,
    //regardless of the http method or whether files are attached. Use this when you need a
    //query string parameter on a POST/PUT (e.g. a file upload). The name is always url-encoded;
    //the value is url-encoded when encode is true (the default), and sent verbatim when false.
    function WithQueryParameter(const name : string; const value : string; const encode : boolean = true) : IHttpRequest;


    // If you have files, we will send a multipart/form-data request. Your parameters will be part of this request
    function WithFile(const filePath : string; const fieldName : string = ''; const contentType : string = '') : IHttpRequest;

    //if the server sends a file, we'll save it as filename
    function WillSaveAsFile(const fileName : string) : IHttpRequest;

    function WillFollowRedirects : IHttpRequest;
    function WillNotFollowRedirects : IHttpRequest;

    function ForceFormData(const value : boolean = true) : IHttpRequest;

    property Headers         : TStrings read GetHeaders;
    property Parameters      : TStrings read GetParameters;
    property QueryParameters : TStrings read GetQueryParameters;
    property UrlSegments     : TStrings read GetUrlSegments;

    property Accept         : string read GetAccept write SetAccept;
    property AcceptEncoding : string read GetAcceptEncoding write setAcceptEncoding;
    property AcceptCharSet  : string read GetAcceptCharSet write SetAcceptCharSet;
    property AcceptLanguage : string read GetAcceptLanguage write SetAcceptLanguage;
    property ContentType    : string read GetContentType write SetContentType;

    property FollowRedirects : boolean read GetFollowRedirects write SetFollowRedirects;
    property AllowHttpDowngrade : boolean read GetAllowHttpDowngrade write SetAllowHttpDowngrade;
    property HttpMethod : THttpMethod read GetHttpMethod write SetHttpMethod;
    property Resource    : string read GetResource write SetResource;
    property ContentLength : Int64 read GetContentLength;
    property SaveAsFile  : string read GetSaveAsFile write SetSaveAsFile;

    property ConnectionTimeout: Integer read GetConnectionTimeout write SetConnectionTimeout;
    property SendTimeout: Integer read GetSendTimeout write SetSendTimeout;
    property ResponseTimeout: Integer read GetResponseTimeout write SetResponseTimeout;
  end;


  {$M-}
  IRestSerializer = interface
  ['{80EFB40E-4D10-4E8C-8C61-D2E663391913}']
    function GetSupportedContentTypes : TArray<string>;
    function Deserialize(const returnType : PTypeInfo; const response : IHttpResponse) : TObject;
    function Serialize(const obj : TObject) : string;
    property SupportedContentTypes : TArray<string> read GetSupportedContentTypes;
  end;
  {$M+}

  IHttpClientInternal = interface
  ['{1F09A9A8-A32E-41F3-811B-BA7D5B352185}']
    function Send(const request : IHttpRequest; const cancellationToken : ICancellationToken = nil) : IHttpResponse;overload;
    function GetBaseUri: string;
    function GetUri : IUri;
  end;


  TUseSerializerFunc = reference to function : IRestSerializer;



  IHttpClient = interface
  ['{27ED69B0-7294-45F8-9DE8-DD0648B2EA80}']
    function GetAllowSelfSignedCertificates : boolean;
    procedure SetAllowSelfSignedCertificates(const value : boolean);

    function GetCertificateFingerprints : string;
    procedure SetCertificateFingerprints(const value : string);

    function GetLastServerCertificateFingerprint : string;

    function GetBaseUri : string;
    procedure SetBaseUri(const value : string);

    function GetUserAgent : string;
    procedure SetUserAgent(const value : string);

    procedure SetAuthType(const value : THttpAuthType);
    function GetAuthType : THttpAuthType;

    function GetUseHttp2 : boolean;
    procedure SetUseHttp2(const value : boolean);

    function GetEnableTLS1_3 : boolean;
    procedure SetEnableTLS1_3(const value : boolean);

    function GetEnableCertificateRevocationCheck : boolean;
    procedure SetEnableCertificateRevocationCheck(const value : boolean);

    function GetUserName : string;
    procedure SetUserName(const value : string);

    function GetPassword : string;
    procedure SetPassword(const value : string);

    function GetProxyUserName : string;
    procedure SetProxyUserName(const value : string);

    function GetProxyPassword : string;
    procedure SetProxyPassword(const value : string);

    function GetProxyUrl : string;
    procedure SetProxyUrl(const value : string);

    function GetProxyBypass : string;
    procedure SetProxyBypass(const value : string);

    function GetConnectionTimeout : integer;
    procedure SetConnectionTimeout(const value : integer);

    function GetSendTimeout : integer;
    procedure SetSendTimeout(const value : integer);

    function GetResponseTimeout : integer;
    procedure SetResponseTimeout(const value : integer);

    function GetMaxResponseSize : Int64;
    procedure SetMaxResponseSize(const value : Int64);

    function CreateRequest(const resource : string) : IHttpRequest;overload;
    function CreateRequest(const uri : IUri) : IHttpRequest;overload;

    //Returns the fully assembled request url (base uri + resource + encoded query string).
    //Useful for logging the exact url that will be sent - the query parameters are not part
    //of the resource until they are assembled and encoded here.
    function GetRequestUrl(const request : IHttpRequest) : string;

    procedure UseSerializer(const useFunc : TUseSerializerFunc);overload;
    procedure UseSerializer(const serializer : IRestSerializer);overload;

    //execute
    function Get(const request : IHttpRequest; const cancellationToken : ICancellationToken = nil) : IHttpResponse;
    function Post(const request : IHttpRequest; const cancellationToken : ICancellationToken = nil) : IHttpResponse;
    function Patch(const request : IHttpRequest; const cancellationToken : ICancellationToken = nil) : IHttpResponse;
    function Put(const request : IHttpRequest; const cancellationToken : ICancellationToken = nil) : IHttpResponse;
    function Delete(const request : IHttpRequest; const cancellationToken : ICancellationToken = nil) : IHttpResponse;
    function Send(const request : IHttpRequest; const cancellationToken : ICancellationToken = nil) : IHttpResponse;

    property AllowSelfSignedCertificates : boolean read GetAllowSelfSignedCertificates write SetAllowSelfSignedCertificates;

    //Certificate pinning. One or more SHA-256 certificate fingerprints separated by ';'. When this is not empty only
    //a server that presents one of these certificates is accepted, any other server causes a
    //EHttpCertificatePinException before any of the request is sent to it. The pin replaces the normal certificate
    //validation, so self-signed certificates are fine, and it takes precedence over AllowSelfSignedCertificates.
    //Case, colons, spaces and hyphens are ignored when setting. Raises EArgumentException if the value is malformed.
    property CertificateFingerprints : string read GetCertificateFingerprints write SetCertificateFingerprints;
    //The SHA-256 fingerprint (uppercase, colon separated) of the certificate that the server presented for the last
    //request. Set whether or not pinning is used, and also when the certificate was rejected. Empty if the last
    //request did not get as far as receiving a certificate, or did not use https.
    property LastServerCertificateFingerprint : string read GetLastServerCertificateFingerprint;

    property AuthType   : THttpAuthType read GetAuthType write SetAuthType;
    property BaseUri    : string read GetBaseUri write SetBaseUri;
    property UserAgent  : string read GetUserAgent write SetUserAgent;
    property UserName  : string read GetUserName write SetUserName;
    property Password : string read GetPassword write SetPassword;

    property ProxyUserName : string read GetProxyUserName write SetProxyUserName;
    property ProxyPassword : string read GetProxyPassword write SetProxyPassword;
    property ProxyUrl : string read GetProxyUrl write SetProxyUrl;
    property ProxyBypass : string read GetProxyBypass write SetProxyBypass;

    property ConnectionTimeout: Integer read GetConnectionTimeout write SetConnectionTimeout;
    property SendTimeout: Integer read GetSendTimeout write SetSendTimeout;
    property ResponseTimeout: Integer read GetResponseTimeout write SetResponseTimeout;
    property MaxResponseSize : Int64 read GetMaxResponseSize write SetMaxResponseSize;


    property UseHttp2   : boolean read GetUseHttp2 write SetUseHttp2;
    property EnableTLS1_3 : boolean read GetEnableTLS1_3 write SetEnableTLS1_3;
    property EnableCertificateRevocationCheck : boolean read GetEnableCertificateRevocationCheck write SetEnableCertificateRevocationCheck;

  end;

{$M-}

  THttpClientFactory = class
  private
   class
    var
      FDefaultConnectionTimeout: Integer;
      FDefaultSendTimeout: Integer;
      FDefaultResponseTimeout: Integer;
    class constructor Create;
  public
    class function CreateClient(const uri: string): IHttpClient;overload;
    class function CreateClient(const uri: IUri): IHttpClient;overload;

    class property DefaultConnectionTimeout: Integer read FDefaultConnectionTimeout write FDefaultConnectionTimeout;
    class property DefaultSendTimeout: Integer read FDefaultSendTimeout write FDefaultSendTimeout;
    class property DefaultResponseTimeout: Integer read FDefaultResponseTimeout write FDefaultResponseTimeout;
  end;

  EHttpClientException = class(Exception)
  private
    FError : NativeUInt;
  public
    constructor Create(const message : string; const errorCode : NativeUInt);reintroduce;
    property ErrorCode : NativeUInt read FError;
  end;

  //Raised when IHttpClient.CertificateFingerprints is set and the server did not present one of those certificates.
  EHttpCertificatePinException = class(EHttpClientException)
  private
    FExpectedFingerprints : string;
    FActualFingerprint : string;
  public
    constructor Create(const expectedFingerprints : string; const actualFingerprint : string);reintroduce;
    //the pinned fingerprints, separated by ';'
    property ExpectedFingerprints : string read FExpectedFingerprints;
    //empty if there was no certificate, ie the connection was not https.
    property ActualFingerprint : string read FActualFingerprint;
  end;


  function HttpMethodToString(const value : THttpMethod) : string;

  function ClientErrorToString(const message : string; const value : HRESULT) : string;

  //Decodes a WINHTTP_CALLBACK_STATUS_SECURE_FAILURE bitmask (WINHTTP_CALLBACK_STATUS_FLAG_*)
  //into a human readable, '; ' separated list of the specific cert/TLS problems.
  function SecureFailureFlagsToString(const flags : DWORD) : string;

const
  cAcceptHeader = 'Accept';
  cAcceptCharsetHeader = 'Accept-Charset';
  cAcceptEncodingHeader = 'Accept-Encoding';
  cAcceptLanguageHeader = 'Accept-Language';
  cAuthorizationHeader = 'Authorization';
  cContentEncodingHeader = 'Content-Encoding';
  cContentLanguageHeader = 'Content-Language';
  cContentLengthHeader = 'Content-Length';
  cContentTypeHeader = 'Content-Type';
  cContentDispositionHeader = 'Content-Disposition';
  cLastModifiedHeader = 'Last-Modified';
  cUserAgentHeader = 'User-Agent';

function UrlEncode(const value: string): string;

implementation

uses
  System.StrUtils,
  VSoft.WinHttp.Api,
  VSoft.HttpClient.WinHttpClient,
  VSoft.HttpClient.MultipartFormData;

function UrlEncode(const value: string): string;
var
  utf8Bytes: TBytes;
  i: Integer;
  b: Byte;
begin
  result := '';
  utf8Bytes := TEncoding.UTF8.GetBytes(value);
  for i := 0 to Length(utf8Bytes) - 1 do
  begin
    b := utf8Bytes[i];
    if (b >= Ord('A')) and (b <= Ord('Z')) then
      result := result + Char(b)
    else if (b >= Ord('a')) and (b <= Ord('z')) then
      result := result + Char(b)
    else if (b >= Ord('0')) and (b <= Ord('9')) then
      result := result + Char(b)
    else if (b = Ord('-')) or (b = Ord('_')) or (b = Ord('.')) or (b = Ord('~')) then
      result := result + Char(b)
    else if b = Ord(' ') then
      result := result + '+'
    else
      result := result + '%' + IntToHex(b, 2);
  end;
end;

function ClientErrorToString(const message : string; const value : HRESULT) : string;
begin
  case value of
    ERROR_WINHTTP_OUT_OF_HANDLES : result := 'Out of handles.';
    ERROR_WINHTTP_TIMEOUT : result := 'Timeout.';
    ERROR_WINHTTP_INTERNAL_ERROR : result := 'Internal error.';
    ERROR_WINHTTP_INVALID_URL : result := 'Invalid url.';
    ERROR_WINHTTP_UNRECOGNIZED_SCHEME : result := 'Unrecognized scheme.';
    ERROR_WINHTTP_NAME_NOT_RESOLVED : result := 'Name not resolved.';
    ERROR_WINHTTP_INVALID_OPTION : result := 'Invalid option.';
    ERROR_WINHTTP_OPTION_NOT_SETTABLE : result := 'Option not settable.';
    ERROR_WINHTTP_SHUTDOWN : result := 'Shutdown.';


    ERROR_WINHTTP_LOGIN_FAILURE : result := 'Login failure.';
    ERROR_WINHTTP_OPERATION_CANCELLED : result := 'Operation cancelled.';
    ERROR_WINHTTP_INCORRECT_HANDLE_TYPE : result := 'Incorrect handle type.';
    ERROR_WINHTTP_INCORRECT_HANDLE_STATE : result := 'Incorrect handle state.';
    ERROR_WINHTTP_CANNOT_CONNECT : result := 'Cannot connect.';
    ERROR_WINHTTP_CONNECTION_ERROR : result := 'Connection error.';
    ERROR_WINHTTP_RESEND_REQUEST : result := 'Resend Request.';

    ERROR_WINHTTP_CLIENT_AUTH_CERT_NEEDED : result := 'The server requires SSL client Authentication.';


  // WinHttpRequest Component errors

    ERROR_WINHTTP_CANNOT_CALL_BEFORE_OPEN : result := 'Cannot call before open.';
    ERROR_WINHTTP_CANNOT_CALL_BEFORE_SEND : result := 'Cannot call before send.';
    ERROR_WINHTTP_CANNOT_CALL_AFTER_SEND : result := 'Cannot call after send.';
    ERROR_WINHTTP_CANNOT_CALL_AFTER_OPEN : result := 'Cannot call after open.';

  // HTTP API errors
    ERROR_WINHTTP_HEADER_NOT_FOUND : result := 'Header not found.';
    ERROR_WINHTTP_INVALID_SERVER_RESPONSE : result := 'Invalid server response.';
    ERROR_WINHTTP_INVALID_HEADER : result := 'Invalid header';
    ERROR_WINHTTP_INVALID_QUERY_REQUEST : result := 'Invalid query request.';
    ERROR_WINHTTP_HEADER_ALREADY_EXISTS : result := 'Header already exists';
    ERROR_WINHTTP_REDIRECT_FAILED : result := 'Redirect failed.';

  // additional WinHttp API error codes

    ERROR_WINHTTP_AUTO_PROXY_SERVICE_ERROR : result := 'A proxy for the specified URL cannot be located.';
    ERROR_WINHTTP_BAD_AUTO_PROXY_SCRIPT : result := 'An error occurred executing the script code in the Proxy Auto-Configuration (PAC) file.';
    ERROR_WINHTTP_UNABLE_TO_DOWNLOAD_SCRIPT : result := 'The PAC file cannot be downloaded.';

    ERROR_WINHTTP_NOT_INITIALIZED : result := 'Not Initialized.';
    ERROR_WINHTTP_SECURE_FAILURE : result := 'One or more errors were found in the Secure Sockets Layer (SSL) certificate sent by the server.';

  // Certificate security errors. These are raised only by the WinHttpRequest
  // component. The WinHTTP Win32 API will return ERROR_WINHTTP_SECURE_FAILE and
  // provide additional information via the WINHTTP_CALLBACK_STATUS_SECURE_FAILURE
  // callback notification.

    ERROR_WINHTTP_SECURE_CERT_DATE_INVALID : result := 'A required certificate is not within its validity period.';
    ERROR_WINHTTP_SECURE_CERT_CN_INVALID : result := 'A certificate CN name does not match the passed value.';
    ERROR_WINHTTP_SECURE_INVALID_CA : result := 'A certificate chain was processed, but terminated in a root certificate that is not trusted by the trust provider.';
    ERROR_WINHTTP_SECURE_CERT_REV_FAILED : result := 'Certificate revocation cannot be checked because the revocation server was offline.';
    ERROR_WINHTTP_SECURE_CHANNEL_ERROR : result := 'An error occurred with a secure channel.';
    ERROR_WINHTTP_SECURE_INVALID_CERT : result := 'Invalid certificate.';
    ERROR_WINHTTP_SECURE_CERT_REVOKED : result := 'A certificate has been revoked';
    ERROR_WINHTTP_SECURE_CERT_WRONG_USAGE : result := 'A certificate is not valid for the requested usage';


    ERROR_WINHTTP_AUTODETECTION_FAILED : result := 'a proxy for the specified URL cannot be located.';
    ERROR_WINHTTP_HEADER_COUNT_EXCEEDED : result := 'A larger number of headers were present in a response than WinHTTP could receive.';
    ERROR_WINHTTP_HEADER_SIZE_OVERFLOW : result := 'The size of headers received exceeds the limit for the request handle';
    ERROR_WINHTTP_CHUNKED_ENCODING_HEADER_SIZE_OVERFLOW : result := 'An overflow condition is encountered in the course of parsing chunked encoding.';
    ERROR_WINHTTP_RESPONSE_DRAIN_OVERFLOW : result := 'An incoming response exceeds an internal WinHTTP size limit.';
    ERROR_WINHTTP_CLIENT_CERT_NO_PRIVATE_KEY : result := 'The context for the SSL client certificate does not have a private key associated with it. The client certificate may have been imported to the computer without the private key.';
    ERROR_WINHTTP_CLIENT_CERT_NO_ACCESS_PRIVATE_KEY : result := 'The application does not have the required privileges to access the private key associated with the client certificate.';

    E_UNEXPECTED : result := 'Unexpected value';
  else
    result := 'Unknown Error 0x' + IntToHex(value,8);
  end;

  result := message + ': ' + result;

end;

function SecureFailureFlagsToString(const flags : DWORD) : string;

  procedure AddReason(const reason : string);
  begin
    if result <> '' then
      result := result + '; ';
    result := result + reason;
  end;

begin
  result := '';
  if (flags and WINHTTP_CALLBACK_STATUS_FLAG_CERT_DATE_INVALID) <> 0 then
    AddReason('the certificate is expired or not yet valid');
  if (flags and WINHTTP_CALLBACK_STATUS_FLAG_CERT_CN_INVALID) <> 0 then
    AddReason('the certificate host name (CN) does not match the requested host');
  if (flags and WINHTTP_CALLBACK_STATUS_FLAG_INVALID_CA) <> 0 then
    AddReason('the certificate was issued by an untrusted certificate authority');
  if (flags and WINHTTP_CALLBACK_STATUS_FLAG_CERT_REV_FAILED) <> 0 then
    AddReason('certificate revocation could not be checked (revocation server offline)');
  if (flags and WINHTTP_CALLBACK_STATUS_FLAG_CERT_REVOKED) <> 0 then
    AddReason('the certificate has been revoked');
  if (flags and WINHTTP_CALLBACK_STATUS_FLAG_INVALID_CERT) <> 0 then
    AddReason('the certificate is invalid');
  if (flags and WINHTTP_CALLBACK_STATUS_FLAG_CERT_WRONG_USAGE) <> 0 then
    AddReason('the certificate is not valid for this usage');
  if (flags and WINHTTP_CALLBACK_STATUS_FLAG_SECURITY_CHANNEL_ERROR) <> 0 then
    AddReason('an error occurred in the secure channel');

  if result = '' then
    result := 'unknown secure failure (0x' + IntToHex(flags, 8) + ')';
end;



function HttpMethodToString(const value : THttpMethod) : string;
begin
  result := GetEnumName(TypeInfo(THttpMethod), Ord(value));
end;



{ THttpClientFactory }

class function THttpClientFactory.CreateClient(const uri : string): IHttpClient;
var
  theUri : IUri;
  error : string;
begin
  if not TUriFactory.TryParseWithError(uri, true, theUri, error)  then
    raise EArgumentOutOfRangeException.Create('Invalid Uri : ' + error );
  result := THttpClientFactory.CreateClient(theUri);
end;

class constructor THttpClientFactory.Create;
begin
  //1min defaults
  FDefaultConnectionTimeout := 60000;
  FDefaultSendTimeout := 60000;
  FDefaultResponseTimeout := 60000;
end;

class function THttpClientFactory.CreateClient(const uri: IUri): IHttpClient;
begin
  result := THttpClient.Create(uri);
  result.ConnectionTimeout := FDefaultConnectionTimeout;
  result.SendTimeout := FDefaultSendTimeout;
  result.ResponseTimeout := FDefaultResponseTimeout;
end;

{ EHttpClientException }

constructor EHttpClientException.Create(const message: string; const errorCode: NativeUInt);
begin
  inherited Create(message);
  FError := errorCode;
end;

{ EHttpCertificatePinException }

constructor EHttpCertificatePinException.Create(const expectedFingerprints, actualFingerprint: string);
var
  actual : string;
begin
  if actualFingerprint <> '' then
    actual := 'The server presented a certificate with the SHA-256 fingerprint ' + actualFingerprint
  else
    actual := 'The server did not present a certificate';
  inherited Create('The server certificate does not match the pinned certificate. ' + actual +
                   ', expected ' + StringReplace(expectedFingerprints, ';', ' or ', [rfReplaceAll]) + '.',
                   ERROR_WINHTTP_SECURE_FAILURE);
  FExpectedFingerprints := expectedFingerprints;
  FActualFingerprint := actualFingerprint;
end;

end.
