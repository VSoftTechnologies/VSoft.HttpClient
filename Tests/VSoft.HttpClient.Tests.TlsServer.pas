unit VSoft.HttpClient.Tests.TlsServer;

//A minimal loopback http/https server for the unit tests. It uses schannel with a self-signed certificate that
//is created on the fly, and records everything the client sends - both the raw bytes from the socket and the
//decrypted bytes - so that a test can prove what did (or did not) go over the wire.
//Not for use outside the tests : it only supports TLS 1.2 and only understands enough http to answer a request.

interface

uses
  System.SysUtils,
  System.Classes,
  System.SyncObjs,
  System.Generics.Collections,
  Winapi.Windows,
  Winapi.Winsock2;

type
  //A self-signed certificate. The private key lives in a temporary key container and the certificate is written
  //to the TEMP folder, both are deleted when the object is freed.
  TTestCertificate = class
  private
    FContext : Pointer;
    FKey : NativeUInt;
    FFileName : string;
    FFingerprint : string;
  public
    constructor Create(const commonName : string);
    destructor Destroy;override;
    //PCCERT_CONTEXT
    property Context : Pointer read FContext;
    property FileName : string read FFileName;
    //SHA-256 of the certificate file, uppercase and colon separated.
    property Fingerprint : string read FFingerprint;
  end;

  TLoopbackServer = class
  private
    type
      TAcceptThread = class(TThread)
      private
        FServer : TLoopbackServer;
      protected
        procedure Execute;override;
      end;

      TConnectionThread = class(TThread)
      private
        FServer : TLoopbackServer;
        FSocket : TSocket;
        FIndex : integer;
        FCertificate : TTestCertificate;
        FCredentials : array[0..1] of NativeUInt;
        FSecurityContext : array[0..1] of NativeUInt;
        FHaveCredentials : boolean;
        FHaveContext : boolean;
        FPending : TBytes; //received from the socket but not yet processed
        function ReceiveRaw : boolean;
        function SendRaw(const data : Pointer; const size : integer) : boolean;
        function DoHandshake : boolean;
        function ReceivePlain(out data : TBytes) : boolean;
        function SendPlain(const value : AnsiString) : boolean;
        function ReadRequest(var buffered : AnsiString; out request : AnsiString) : boolean;
        procedure HandleConnection;
      protected
        procedure Execute;override;
      end;
  private
    FCertificate : TTestCertificate;
    FNextCertificate : TTestCertificate;
    FListenSocket : TSocket;
    FPort : Word;
    FAcceptThread : TAcceptThread;
    FConnections : TObjectList<TConnectionThread>;
    FLock : TCriticalSection;
    FStopping : TEvent;
    FStarted : boolean;
    FConnectionCount : integer;
    FFinishedCount : integer;
    FHandshakeCount : integer;
    FRequestCount : integer;
    FRawReceived : TBytes;
    FPlainReceived : AnsiString;
    FConnectReceived : AnsiString;

    FActAsProxy : boolean;
    FProxyNeedsAuth : boolean;
    FProxyRejectFirst : boolean;
    FConnectRequestCount : integer;
    FRedirectTo : string;
    FResponses : TList<AnsiString>;
    FNeverRespond : boolean;
    FDropAfterResponse : boolean;
    function GetConnectionCount : integer;
    function GetFinishedCount : integer;
    function GetHandshakeCount : integer;
    function GetRequestCount : integer;
    function GetPlainReceived : string;
    function GetConnectReceived : string;
  public
    //pass nil for certificate to get a plain http server. The certificate is not owned.
    constructor Create(const certificate : TTestCertificate);
    destructor Destroy;override;
    procedure Start;
    procedure Stop;

    function BaseUri : string;
    //waits until the server has completely finished with count connections. When this returns true everything the
    //client sent on them has been recorded.
    function WaitForFinishedConnections(const count : integer; const timeoutMs : Cardinal = 5000) : boolean;
    function WaitForRequests(const count : integer; const timeoutMs : Cardinal = 5000) : boolean;
    //true if a TLS application data record was received. http is only ever sent in those.
    function ReceivedApplicationData : boolean;

    property Port : Word read FPort;
    property ConnectionCount : integer read GetConnectionCount;
    property HandshakeCount : integer read GetHandshakeCount;
    property RequestCount : integer read GetRequestCount;
    //the decrypted bytes for a https server, or just the bytes for a http server.
    property PlainReceived : string read GetPlainReceived;
    //everything received before the TLS handshake when acting as a proxy.
    property ConnectReceived : string read GetConnectReceived;

    //configuration - set before calling Start.

    //adds a complete response to send instead of the default. Each one is used once, in the order they were added.
    procedure QueueResponse(const value : AnsiString);

    //when set, the second and later connections get this certificate.
    property NextCertificate : TTestCertificate read FNextCertificate write FNextCertificate;
    //answer CONNECT, then do the TLS handshake on the same connection as though we were the target.
    property ActAsProxy : boolean read FActAsProxy write FActAsProxy;
    //respond to a CONNECT that has no Proxy-Authorization header with a 407
    property ProxyNeedsAuth : boolean read FProxyNeedsAuth write FProxyNeedsAuth;
    //respond to the first CONNECT with a 407, even if it has credentials.
    property ProxyRejectFirst : boolean read FProxyRejectFirst write FProxyRejectFirst;
    property RedirectTo : string read FRedirectTo write FRedirectTo;
    property NeverRespond : boolean read FNeverRespond write FNeverRespond;
    //close the connection after each response
    property DropAfterResponse : boolean read FDropAfterResponse write FDropAfterResponse;
  end;

implementation

{$WARN SYMBOL_PLATFORM OFF}

uses
  System.IOUtils;

const
  cCrypt32 = 'crypt32.dll';
  cNCrypt = 'ncrypt.dll';
  cAdvapi32 = 'advapi32.dll';
  cSecur32 = 'secur32.dll';

  X509_ASN_ENCODING = 1;
  CERT_X500_NAME_STR = 3;

  PROV_RSA_AES = 24;
  CRYPT_VERIFYCONTEXT = $F0000000;
  CALG_SHA_256 = $0000800C;
  HP_HASHVAL = 2;

  SECPKG_CRED_INBOUND = 1;
  SCHANNEL_CRED_VERSION = 4;
  SP_PROT_TLS1_2_SERVER = $00000400;

  ASC_REQ_REPLAY_DETECT = $00000004;
  ASC_REQ_SEQUENCE_DETECT = $00000008;
  ASC_REQ_CONFIDENTIALITY = $00000010;
  ASC_REQ_ALLOCATE_MEMORY = $00000100;
  ASC_REQ_STREAM = $00010000;

  SECBUFFER_VERSION = 0;
  SECBUFFER_EMPTY = 0;
  SECBUFFER_DATA = 1;
  SECBUFFER_TOKEN = 2;
  SECBUFFER_EXTRA = 5;
  SECBUFFER_STREAM_TRAILER = 6;
  SECBUFFER_STREAM_HEADER = 7;

  SECPKG_ATTR_STREAM_SIZES = 4;

  SEC_E_OK = 0;
  SEC_I_CONTINUE_NEEDED = $00090312;
  SEC_E_INCOMPLETE_MESSAGE = Integer($80090318);

  cTlsApplicationData = 23;

type
  TCryptBlob = record
    cbData : DWORD;
    pbData : PByte;
  end;

  TCertContext = record
    dwCertEncodingType : DWORD;
    pbCertEncoded : PByte;
    cbCertEncoded : DWORD;
    pCertInfo : Pointer;
    hCertStore : Pointer;
  end;
  PCertContext = ^TCertContext;

  TCryptKeyProvInfo = record
    pwszContainerName : PWideChar;
    pwszProvName : PWideChar;
    dwProvType : DWORD;
    dwFlags : DWORD;
    cProvParam : DWORD;
    rgProvParam : Pointer;
    dwKeySpec : DWORD;
  end;

  TCryptAlgorithmIdentifier = record
    pszObjId : PAnsiChar;
    Parameters : TCryptBlob;
  end;

  TSchannelCred = record
    dwVersion : DWORD;
    cCreds : DWORD;
    paCred : Pointer;
    hRootStore : Pointer;
    cMappers : DWORD;
    aphMappers : Pointer;
    cSupportedAlgs : DWORD;
    palgSupportedAlgs : Pointer;
    grbitEnabledProtocols : DWORD;
    dwMinimumCipherStrength : DWORD;
    dwMaximumCipherStrength : DWORD;
    dwSessionLifespan : DWORD;
    dwFlags : DWORD;
    dwCredFormat : DWORD;
  end;

  TSecBuffer = record
    cbBuffer : DWORD;
    BufferType : DWORD;
    pvBuffer : Pointer;
  end;

  TSecBufferDesc = record
    ulVersion : DWORD;
    cBuffers : DWORD;
    pBuffers : Pointer;
  end;

  TStreamSizes = record
    cbHeader : DWORD;
    cbTrailer : DWORD;
    cbMaximumMessage : DWORD;
    cBuffers : DWORD;
    cbBlockSize : DWORD;
  end;

function NCryptOpenStorageProvider(out provider : NativeUInt; providerName : PWideChar; flags : DWORD) : integer;stdcall;external cNCrypt;
function NCryptCreatePersistedKey(provider : NativeUInt; out key : NativeUInt; algId, keyName : PWideChar; legacyKeySpec, flags : DWORD) : integer;stdcall;external cNCrypt;
function NCryptSetProperty(handle : NativeUInt; propName : PWideChar; input : Pointer; inputSize, flags : DWORD) : integer;stdcall;external cNCrypt;
function NCryptFinalizeKey(key : NativeUInt; flags : DWORD) : integer;stdcall;external cNCrypt;
function NCryptDeleteKey(key : NativeUInt; flags : DWORD) : integer;stdcall;external cNCrypt;
function NCryptFreeObject(handle : NativeUInt) : integer;stdcall;external cNCrypt;

function CertStrToNameW(encoding : DWORD; x500 : PWideChar; strType : DWORD; reserved : Pointer; encoded : PByte; var encodedSize : DWORD; error : Pointer) : BOOL;stdcall;external cCrypt32;
function CertCreateSelfSignCertificate(provOrKey : NativeUInt; subject : Pointer; flags : DWORD; keyProvInfo, sigAlg, startTime, endTime, extensions : Pointer) : PCertContext;stdcall;external cCrypt32;
function CertFreeCertificateContext(context : Pointer) : BOOL;stdcall;external cCrypt32;

function CryptAcquireContextW(out provider : NativeUInt; container, providerName : PWideChar; provType, flags : DWORD) : BOOL;stdcall;external cAdvapi32;
function CryptReleaseContext(provider : NativeUInt; flags : DWORD) : BOOL;stdcall;external cAdvapi32;
function CryptCreateHash(provider : NativeUInt; algId : DWORD; key : NativeUInt; flags : DWORD; out hash : NativeUInt) : BOOL;stdcall;external cAdvapi32;
function CryptHashData(hash : NativeUInt; data : Pointer; size, flags : DWORD) : BOOL;stdcall;external cAdvapi32;
function CryptGetHashParam(hash : NativeUInt; param : DWORD; data : Pointer; var size : DWORD; flags : DWORD) : BOOL;stdcall;external cAdvapi32;
function CryptDestroyHash(hash : NativeUInt) : BOOL;stdcall;external cAdvapi32;

function AcquireCredentialsHandleW(principal, package : PWideChar; credentialUse : DWORD; logonId, authData, getKeyFn, getKeyArg : Pointer; credential, expiry : Pointer) : integer;stdcall;external cSecur32;
function FreeCredentialsHandle(credential : Pointer) : integer;stdcall;external cSecur32;
function AcceptSecurityContext(credential, context, input : Pointer; contextReq, targetDataRep : DWORD; newContext, output : Pointer; out contextAttr : DWORD; expiry : Pointer) : integer;stdcall;external cSecur32;
function DeleteSecurityContext(context : Pointer) : integer;stdcall;external cSecur32;
function FreeContextBuffer(buffer : Pointer) : integer;stdcall;external cSecur32;
function QueryContextAttributesW(context : Pointer; attribute : DWORD; buffer : Pointer) : integer;stdcall;external cSecur32;
function EncryptMessage(context : Pointer; qop : DWORD; message : Pointer; seqNo : DWORD) : integer;stdcall;external cSecur32;
function DecryptMessage(context, message : Pointer; seqNo : DWORD; qop : Pointer) : integer;stdcall;external cSecur32;

procedure CheckStatus(const status : integer; const what : string);
begin
  if status <> 0 then
    raise Exception.Create(what + ' failed : 0x' + IntToHex(status, 8));
end;

procedure InitBuffer(var buffer : TSecBuffer; const bufferType : DWORD; const data : Pointer; const size : DWORD);
begin
  buffer.BufferType := bufferType;
  buffer.pvBuffer := data;
  buffer.cbBuffer := size;
end;

procedure InitBufferDesc(var desc : TSecBufferDesc; const buffers : Pointer; const count : DWORD);
begin
  desc.ulVersion := SECBUFFER_VERSION;
  desc.cBuffers := count;
  desc.pBuffers := buffers;
end;

//deliberately not the api that the http client uses, so that the tests check it against something independent.
function Sha256Fingerprint(const data : TBytes) : string;
var
  provider : NativeUInt;
  hash : NativeUInt;
  digest : array[0..31] of Byte;
  digestSize : DWORD;
  i : integer;
begin
  Win32Check(CryptAcquireContextW(provider, nil, nil, PROV_RSA_AES, CRYPT_VERIFYCONTEXT));
  try
    Win32Check(CryptCreateHash(provider, CALG_SHA_256, 0, 0, hash));
    try
      Win32Check(CryptHashData(hash, @data[0], Length(data), 0));
      digestSize := SizeOf(digest);
      Win32Check(CryptGetHashParam(hash, HP_HASHVAL, @digest[0], digestSize, 0));
    finally
      CryptDestroyHash(hash);
    end;
  finally
    CryptReleaseContext(provider, 0);
  end;
  result := '';
  for i := 0 to High(digest) do
  begin
    if i > 0 then
      result := result + ':';
    result := result + IntToHex(digest[i], 2);
  end;
end;

{ TTestCertificate }

constructor TTestCertificate.Create(const commonName: string);
var
  provider : NativeUInt;
  providerName : string;
  keyName : string;
  guid : TGUID;
  keyLength : DWORD;
  subject : TCryptBlob;
  subjectBytes : TBytes;
  subjectSize : DWORD;
  subjectText : string;
  keyProvInfo : TCryptKeyProvInfo;
  sigAlg : TCryptAlgorithmIdentifier;
  encoded : TBytes;
begin
  CheckStatus(CreateGUID(guid), 'CreateGUID');
  keyName := 'VSoft.HttpClient.Tests.' + GUIDToString(guid);
  providerName := 'Microsoft Software Key Storage Provider';

  CheckStatus(NCryptOpenStorageProvider(provider, PWideChar(providerName), 0), 'NCryptOpenStorageProvider');
  try
    CheckStatus(NCryptCreatePersistedKey(provider, FKey, 'RSA', PWideChar(keyName), 0, 0), 'NCryptCreatePersistedKey');
  finally
    NCryptFreeObject(provider);
  end;
  keyLength := 2048;
  CheckStatus(NCryptSetProperty(FKey, 'Length', @keyLength, SizeOf(keyLength), 0), 'NCryptSetProperty');
  CheckStatus(NCryptFinalizeKey(FKey, 0), 'NCryptFinalizeKey');

  subjectText := 'CN=' + commonName;
  subjectSize := 0;
  Win32Check(CertStrToNameW(X509_ASN_ENCODING, PWideChar(subjectText), CERT_X500_NAME_STR, nil, nil, subjectSize, nil));
  SetLength(subjectBytes, subjectSize);
  Win32Check(CertStrToNameW(X509_ASN_ENCODING, PWideChar(subjectText), CERT_X500_NAME_STR, nil, @subjectBytes[0], subjectSize, nil));
  subject.cbData := subjectSize;
  subject.pbData := @subjectBytes[0];

  ZeroMemory(@keyProvInfo, SizeOf(keyProvInfo));
  keyProvInfo.pwszContainerName := PWideChar(keyName);
  keyProvInfo.pwszProvName := PWideChar(providerName);

  ZeroMemory(@sigAlg, SizeOf(sigAlg));
  sigAlg.pszObjId := '1.2.840.113549.1.1.11'; //sha256RSA

  FContext := CertCreateSelfSignCertificate(FKey, @subject, 0, @keyProvInfo, @sigAlg, nil, nil, nil);
  if FContext = nil then
    RaiseLastOSError;

  SetLength(encoded, PCertContext(FContext)^.cbCertEncoded);
  Move(PCertContext(FContext)^.pbCertEncoded^, encoded[0], Length(encoded));
  FFileName := TPath.Combine(TPath.GetTempPath, keyName + '.cer');
  TFile.WriteAllBytes(FFileName, encoded);

  FFingerprint := Sha256Fingerprint(TFile.ReadAllBytes(FFileName));
end;

destructor TTestCertificate.Destroy;
begin
  if FContext <> nil then
    CertFreeCertificateContext(FContext);
  if FKey <> 0 then
    NCryptDeleteKey(FKey, 0); //also frees the handle
  if FFileName <> '' then
    System.SysUtils.DeleteFile(FFileName);
  inherited;
end;

{ TLoopbackServer.TAcceptThread }

procedure TLoopbackServer.TAcceptThread.Execute;
var
  client : TSocket;
  connection : TConnectionThread;
begin
  while not Terminated do
  begin
    client := accept(FServer.FListenSocket, nil, nil);
    if client = INVALID_SOCKET then
      exit;
    connection := TConnectionThread.Create(true);
    connection.FServer := FServer;
    connection.FSocket := client;
    FServer.FLock.Enter;
    try
      connection.FIndex := FServer.FConnectionCount;
      Inc(FServer.FConnectionCount);
      connection.FCertificate := FServer.FCertificate;
      if (connection.FIndex > 0) and (FServer.FNextCertificate <> nil) then
        connection.FCertificate := FServer.FNextCertificate;
      FServer.FConnections.Add(connection);
    finally
      FServer.FLock.Leave;
    end;
    connection.Start;
  end;
end;

{ TLoopbackServer.TConnectionThread }

function TLoopbackServer.TConnectionThread.ReceiveRaw: boolean;
var
  buffer : array[0..16383] of Byte;
  count : integer;
  oldLength : integer;
begin
  count := recv(FSocket, buffer, SizeOf(buffer), 0);
  result := count > 0;
  if not result then
    exit;
  oldLength := Length(FPending);
  SetLength(FPending, oldLength + count);
  Move(buffer[0], FPending[oldLength], count);

  FServer.FLock.Enter;
  try
    oldLength := Length(FServer.FRawReceived);
    SetLength(FServer.FRawReceived, oldLength + count);
    Move(buffer[0], FServer.FRawReceived[oldLength], count);
  finally
    FServer.FLock.Leave;
  end;
end;

function TLoopbackServer.TConnectionThread.SendRaw(const data: Pointer; const size: integer): boolean;
var
  position : integer;
  count : integer;
begin
  position := 0;
  while position < size do
  begin
    count := send(FSocket, Pointer(NativeUInt(data) + NativeUInt(position))^, size - position, 0);
    if count <= 0 then
      exit(false);
    Inc(position, count);
  end;
  result := true;
end;

function TLoopbackServer.TConnectionThread.DoHandshake: boolean;
var
  schannelCred : TSchannelCred;
  certContext : Pointer;
  expiry : Int64;
  inBuffers : array[0..1] of TSecBuffer;
  outBuffers : array[0..0] of TSecBuffer;
  inDesc : TSecBufferDesc;
  outDesc : TSecBufferDesc;
  attributes : DWORD;
  status : integer;
  contextIn : Pointer;
  extra : integer;
begin
  result := false;
  ZeroMemory(@schannelCred, SizeOf(schannelCred));
  certContext := FCertificate.Context;
  schannelCred.dwVersion := SCHANNEL_CRED_VERSION;
  schannelCred.cCreds := 1;
  schannelCred.paCred := @certContext;
  schannelCred.grbitEnabledProtocols := SP_PROT_TLS1_2_SERVER;
  if AcquireCredentialsHandleW(nil, 'Microsoft Unified Security Protocol Provider', SECPKG_CRED_INBOUND, nil,
                               @schannelCred, nil, nil, @FCredentials, @expiry) <> SEC_E_OK then
    exit;
  FHaveCredentials := true;

  if (Length(FPending) = 0) and (not ReceiveRaw) then
    exit;

  while true do
  begin
    InitBuffer(inBuffers[0], SECBUFFER_TOKEN, @FPending[0], Length(FPending));
    InitBuffer(inBuffers[1], SECBUFFER_EMPTY, nil, 0);
    InitBufferDesc(inDesc, @inBuffers[0], 2);
    InitBuffer(outBuffers[0], SECBUFFER_TOKEN, nil, 0);
    InitBufferDesc(outDesc, @outBuffers[0], 1);

    contextIn := nil;
    if FHaveContext then
      contextIn := @FSecurityContext;

    status := AcceptSecurityContext(@FCredentials, contextIn, @inDesc,
                                    ASC_REQ_REPLAY_DETECT or ASC_REQ_SEQUENCE_DETECT or ASC_REQ_CONFIDENTIALITY or
                                    ASC_REQ_ALLOCATE_MEMORY or ASC_REQ_STREAM,
                                    0, @FSecurityContext, @outDesc, attributes, @expiry);
    if status = SEC_E_INCOMPLETE_MESSAGE then
    begin
      if not ReceiveRaw then
        exit;
      continue;
    end;
    if (status <> SEC_E_OK) and (status <> SEC_I_CONTINUE_NEEDED) then
      exit;
    FHaveContext := true;

    if outBuffers[0].pvBuffer <> nil then
    begin
      SendRaw(outBuffers[0].pvBuffer, outBuffers[0].cbBuffer);
      FreeContextBuffer(outBuffers[0].pvBuffer);
    end;

    //keep whatever was not part of the handshake message we just processed.
    extra := 0;
    if inBuffers[1].BufferType = SECBUFFER_EXTRA then
      extra := inBuffers[1].cbBuffer;
    FPending := Copy(FPending, Length(FPending) - extra, extra);

    if status = SEC_E_OK then
      break;
    if (Length(FPending) = 0) and (not ReceiveRaw) then
      exit;
  end;

  result := true;
  FServer.FLock.Enter;
  try
    Inc(FServer.FHandshakeCount);
  finally
    FServer.FLock.Leave;
  end;
end;

function TLoopbackServer.TConnectionThread.ReceivePlain(out data: TBytes): boolean;
var
  buffers : array[0..3] of TSecBuffer;
  desc : TSecBufferDesc;
  status : integer;
  i : integer;
  extra : TBytes;
begin
  data := nil;
  if FCertificate = nil then
  begin
    result := ReceiveRaw;
    data := FPending;
    FPending := nil;
    exit;
  end;

  while true do
  begin
    if Length(FPending) > 0 then
    begin
      InitBuffer(buffers[0], SECBUFFER_DATA, @FPending[0], Length(FPending));
      for i := 1 to 3 do
        InitBuffer(buffers[i], SECBUFFER_EMPTY, nil, 0);
      InitBufferDesc(desc, @buffers[0], 4);
      status := DecryptMessage(@FSecurityContext, @desc, 0, nil);
      if status = SEC_E_OK then
      begin
        extra := nil;
        for i := 1 to 3 do
        begin
          if (buffers[i].BufferType = SECBUFFER_DATA) and (buffers[i].cbBuffer > 0) then
          begin
            SetLength(data, buffers[i].cbBuffer);
            Move(buffers[i].pvBuffer^, data[0], Length(data));
          end
          else if buffers[i].BufferType = SECBUFFER_EXTRA then
            extra := Copy(FPending, Length(FPending) - integer(buffers[i].cbBuffer), buffers[i].cbBuffer);
        end;
        FPending := extra;
        if Length(data) > 0 then
          exit(true);
        continue;
      end;
      //anything else is the client closing the TLS session, or something we don't support
      if status <> SEC_E_INCOMPLETE_MESSAGE then
        exit(false);
    end;
    if not ReceiveRaw then
      exit(false);
  end;
end;

function TLoopbackServer.TConnectionThread.SendPlain(const value: AnsiString): boolean;
var
  sizes : TStreamSizes;
  buffers : array[0..3] of TSecBuffer;
  desc : TSecBufferDesc;
  data : TBytes;
begin
  if FCertificate = nil then
    exit(SendRaw(PAnsiChar(value), Length(value)));

  //responses are always much smaller than the maximum message size
  if QueryContextAttributesW(@FSecurityContext, SECPKG_ATTR_STREAM_SIZES, @sizes) <> SEC_E_OK then
    exit(false);
  SetLength(data, integer(sizes.cbHeader) + Length(value) + integer(sizes.cbTrailer));
  Move(PAnsiChar(value)^, data[sizes.cbHeader], Length(value));
  InitBuffer(buffers[0], SECBUFFER_STREAM_HEADER, @data[0], sizes.cbHeader);
  InitBuffer(buffers[1], SECBUFFER_DATA, @data[sizes.cbHeader], Length(value));
  InitBuffer(buffers[2], SECBUFFER_STREAM_TRAILER, @data[integer(sizes.cbHeader) + Length(value)], sizes.cbTrailer);
  InitBuffer(buffers[3], SECBUFFER_EMPTY, nil, 0);
  InitBufferDesc(desc, @buffers[0], 4);
  if EncryptMessage(@FSecurityContext, 0, @desc, 0) <> SEC_E_OK then
    exit(false);
  result := SendRaw(@data[0], buffers[0].cbBuffer + buffers[1].cbBuffer + buffers[2].cbBuffer);
end;

//reads the headers and the body (if there is a content length)
function TLoopbackServer.TConnectionThread.ReadRequest(var buffered: AnsiString; out request: AnsiString): boolean;
var
  data : TBytes;
  chunk : AnsiString;
  headerEnd : integer;
  position : integer;
  total : integer;
  headers : string;
begin
  request := '';
  while true do
  begin
    headerEnd := Pos(AnsiString(#13#10#13#10), buffered);
    if headerEnd > 0 then
    begin
      total := headerEnd + 3;
      headers := LowerCase(string(Copy(buffered, 1, total)));
      position := Pos('content-length:', headers);
      if position > 0 then
      begin
        headers := Copy(headers, position + Length('content-length:'), MaxInt);
        total := total + StrToIntDef(Trim(Copy(headers, 1, Pos(#13, headers) - 1)), 0);
      end;
      if Length(buffered) >= total then
      begin
        request := Copy(buffered, 1, total);
        Delete(buffered, 1, total);
        exit(true);
      end;
    end;

    if not ReceivePlain(data) then
      exit(false);
    SetString(chunk, PAnsiChar(@data[0]), Length(data));
    buffered := buffered + chunk;
    FServer.FLock.Enter;
    try
      FServer.FPlainReceived := FServer.FPlainReceived + chunk;
    finally
      FServer.FLock.Leave;
    end;
  end;
end;

procedure TLoopbackServer.TConnectionThread.HandleConnection;
var
  buffered : AnsiString;
  request : AnsiString;
  response : AnsiString;
  requestIndex : integer;
  connectIndex : integer;
  connected : boolean;
begin
  if FServer.FActAsProxy then
  begin
    connected := false;
    while not connected do
    begin
      buffered := '';
      while Pos(AnsiString(#13#10#13#10), buffered) = 0 do
      begin
        if not ReceiveRaw then
          exit;
        SetString(buffered, PAnsiChar(@FPending[0]), Length(FPending));
      end;
      FPending := nil;
      FServer.FLock.Enter;
      try
        FServer.FConnectReceived := FServer.FConnectReceived + buffered;
        connectIndex := FServer.FConnectRequestCount;
        Inc(FServer.FConnectRequestCount);
      finally
        FServer.FLock.Leave;
      end;
      connected := (not FServer.FProxyNeedsAuth) or (Pos('proxy-authorization:', LowerCase(string(buffered))) > 0);
      if FServer.FProxyRejectFirst and (connectIndex = 0) then
        connected := false;
      if connected then
        response := 'HTTP/1.1 200 Connection established'#13#10#13#10
      else
        response := 'HTTP/1.1 407 Proxy Authentication Required'#13#10 +
                    'Proxy-Authenticate: Basic realm="test"'#13#10'Content-Length: 0'#13#10#13#10;
      if not SendRaw(PAnsiChar(response), Length(response)) then
        exit;
    end;
    buffered := '';
  end;

  if (FCertificate <> nil) and (not DoHandshake) then
    exit;

  while ReadRequest(buffered, request) do
  begin
    FServer.FLock.Enter;
    try
      requestIndex := FServer.FRequestCount;
      Inc(FServer.FRequestCount);
    finally
      FServer.FLock.Leave;
    end;

    if FServer.FNeverRespond then
    begin
      FServer.FStopping.WaitFor(INFINITE);
      exit;
    end;

    if requestIndex < FServer.FResponses.Count then
      response := FServer.FResponses[requestIndex]
    else if FServer.FRedirectTo <> '' then
      response := 'HTTP/1.1 302 Found'#13#10'Location: ' + AnsiString(FServer.FRedirectTo) + #13#10'Content-Length: 0'#13#10#13#10
    else
      response := 'HTTP/1.1 200 OK'#13#10'Content-Type: text/plain'#13#10'Content-Length: 2'#13#10#13#10'ok';
    if not SendPlain(response) then
      exit;
    if FServer.FDropAfterResponse then
      exit;
  end;
end;

procedure TLoopbackServer.TConnectionThread.Execute;
begin
  try
    HandleConnection;
  finally
    if FHaveContext then
      DeleteSecurityContext(@FSecurityContext);
    if FHaveCredentials then
      FreeCredentialsHandle(@FCredentials);
    FServer.FLock.Enter;
    try
      closesocket(FSocket);
      FSocket := INVALID_SOCKET;
      Inc(FServer.FFinishedCount);
    finally
      FServer.FLock.Leave;
    end;
  end;
end;

{ TLoopbackServer }

constructor TLoopbackServer.Create(const certificate: TTestCertificate);
var
  data : TWSAData;
begin
  CheckStatus(WSAStartup($0202, data), 'WSAStartup');
  FCertificate := certificate;
  FListenSocket := INVALID_SOCKET;
  FLock := TCriticalSection.Create;
  FStopping := TEvent.Create(nil, true, false, '');
  FConnections := TObjectList<TConnectionThread>.Create(true);
  FResponses := TList<AnsiString>.Create;
end;

destructor TLoopbackServer.Destroy;
begin
  Stop;
  FConnections.Free;
  FResponses.Free;
  FStopping.Free;
  FLock.Free;
  WSACleanup;
  inherited;
end;

procedure TLoopbackServer.QueueResponse(const value: AnsiString);
begin
  FResponses.Add(value);
end;

procedure TLoopbackServer.Start;
var
  address : TSockAddrIn;
  addressSize : integer;
begin
  FListenSocket := socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
  if FListenSocket = INVALID_SOCKET then
    RaiseLastOSError(WSAGetLastError);
  ZeroMemory(@address, SizeOf(address));
  address.sin_family := AF_INET;
  address.sin_addr.S_addr := htonl($7F000001);
  if bind(FListenSocket, TSockAddr(address), SizeOf(address)) <> 0 then
    RaiseLastOSError(WSAGetLastError);
  if listen(FListenSocket, SOMAXCONN) <> 0 then
    RaiseLastOSError(WSAGetLastError);
  addressSize := SizeOf(address);
  if getsockname(FListenSocket, TSockAddr(address), addressSize) <> 0 then
    RaiseLastOSError(WSAGetLastError);
  FPort := ntohs(address.sin_port);
  FStarted := true;
  FAcceptThread := TAcceptThread.Create(true);
  FAcceptThread.FServer := Self;
  FAcceptThread.Start;
end;

procedure TLoopbackServer.Stop;
var
  i : integer;
begin
  if not FStarted then
    exit;
  FStarted := false;
  FStopping.SetEvent;
  closesocket(FListenSocket);
  //the accept thread is the only thing that adds connections
  FAcceptThread.WaitFor;
  FreeAndNil(FAcceptThread);
  FLock.Enter;
  try
    for i := 0 to FConnections.Count - 1 do
      if FConnections[i].FSocket <> INVALID_SOCKET then
        shutdown(FConnections[i].FSocket, SD_BOTH);
  finally
    FLock.Leave;
  end;
  for i := 0 to FConnections.Count - 1 do
    FConnections[i].WaitFor;
end;

function TLoopbackServer.BaseUri: string;
begin
  if FCertificate <> nil then
    result := 'https://127.0.0.1:' + IntToStr(FPort)
  else
    result := 'http://127.0.0.1:' + IntToStr(FPort);
end;

function TLoopbackServer.WaitForFinishedConnections(const count: integer; const timeoutMs: Cardinal): boolean;
var
  start : Cardinal;
begin
  start := GetTickCount;
  repeat
    result := GetFinishedCount >= count;
    if not result then
      Sleep(5);
  until result or (GetTickCount - start > timeoutMs);
end;

function TLoopbackServer.WaitForRequests(const count: integer; const timeoutMs: Cardinal): boolean;
var
  start : Cardinal;
begin
  start := GetTickCount;
  repeat
    result := GetRequestCount >= count;
    if not result then
      Sleep(5);
  until result or (GetTickCount - start > timeoutMs);
end;

//walks the TLS record headers : type(1) version(2) length(2). Only valid when there was a single connection
//or every connection ended on a record boundary.
function TLoopbackServer.ReceivedApplicationData: boolean;
var
  position : integer;
begin
  result := false;
  FLock.Enter;
  try
    position := 0;
    while position + 5 <= Length(FRawReceived) do
    begin
      if FRawReceived[position] = cTlsApplicationData then
        exit(true);
      position := position + 5 + (FRawReceived[position + 3] shl 8) + FRawReceived[position + 4];
    end;
  finally
    FLock.Leave;
  end;
end;

function TLoopbackServer.GetConnectionCount: integer;
begin
  FLock.Enter;
  try
    result := FConnectionCount;
  finally
    FLock.Leave;
  end;
end;

function TLoopbackServer.GetFinishedCount: integer;
begin
  FLock.Enter;
  try
    result := FFinishedCount;
  finally
    FLock.Leave;
  end;
end;

function TLoopbackServer.GetHandshakeCount: integer;
begin
  FLock.Enter;
  try
    result := FHandshakeCount;
  finally
    FLock.Leave;
  end;
end;

function TLoopbackServer.GetRequestCount: integer;
begin
  FLock.Enter;
  try
    result := FRequestCount;
  finally
    FLock.Leave;
  end;
end;

function TLoopbackServer.GetPlainReceived: string;
begin
  FLock.Enter;
  try
    result := string(FPlainReceived);
  finally
    FLock.Leave;
  end;
end;

function TLoopbackServer.GetConnectReceived: string;
begin
  FLock.Enter;
  try
    result := string(FConnectReceived);
  finally
    FLock.Leave;
  end;
end;

end.
