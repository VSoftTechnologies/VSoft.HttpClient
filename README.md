# VSoft.HttpClient

This is a simple Delphi wrapper over WinHttp. 

This project was created in support for the DPM project (ie needs to support XE2 or later), it's not well tested, so far I have only tested the functionality I needed. If you need a fully fledged well tested http client, I would recommend you stick with one of the more established libraries like Indy or ICS. That said, I would welcome contributions to flesh it out.

Supports canceling requests via VSoft.CancellationToken (dependency).

Works with Delphi XE2 or later.

## ReasonPhrase and ErrorMessage

Some servers put the error text in the reason phrase of the status line. Proxmox VE does this, and the body is often only `{"data":null}`:

```
HTTP/1.1 500 VM 100 is not running
```

`IHttpResponse` has two properties for this text:

| Property | Value for the response above | Where it comes from |
| --- | --- | --- |
| `ReasonPhrase` | `VM 100 is not running` | The status line, as the server sent it |
| `ErrorMessage` | `Internal Server Error` | A fixed table of standard texts for each status code. It is empty for a 2xx status |

```delphi
  response := client.Get(client.CreateRequest('/api2/json/nodes/pve/qemu/100/status/current'));
  if response.StatusCode <> 200 then
  begin
    if response.ReasonPhrase <> '' then
      raise Exception.Create(response.ReasonPhrase)
    else
      raise Exception.Create(response.ErrorMessage);
  end;
```

* `ReasonPhrase` is empty when the server sent no reason phrase. HTTP/2 has no reason phrase, and an HTTP/1.1 server can send an empty one. It is never filled in from the table.
* After a redirect, or after the request is sent again with credentials because of a 401 or 407, `ReasonPhrase` is from the final response.
* WinHTTP decodes the status line with the ANSI code page of the process, not as UTF-8. Non-ASCII text is correct only when the server uses that code page. For example, UTF-8 text is correct when Windows uses code page 65001 ("Use Unicode UTF-8 for worldwide language support"), and is garbled with code page 1252.
* `ErrorMessage` has not changed.

`ReasonPhrase` was added in version 2.16.0. It is a new member of the `IHttpResponse` interface, so a class outside this library that implements `IHttpResponse`, for example a test double, must add `GetReasonPhrase`.

## Certificate pinning

Use certificate pinning to talk to a server that has a self-signed certificate, without accepting every other certificate as well. Set `CertificateFingerprints` to the SHA-256 fingerprint of the certificate that you trust:

```delphi
var
  client : IHttpClient;
  response : IHttpResponse;
begin
  client := THttpClientFactory.CreateClient('https://proxmox.local:8006');
  client.CertificateFingerprints := '3F:A1:...:9C'; //all 32 bytes, as shown by the server
  try
    response := client.Get(client.CreateRequest('/api2/json/version').WithHeader('Authorization', token));
  except
    on E : EHttpCertificatePinException do
      Writeln('Expected ' + E.ExpectedFingerprints + ' but the server has ' + E.ActualFingerprint);
  end;
end;
```

* Separate fingerprints with `;` to accept more than one certificate, for example while a certificate is being replaced.
* Case, colons, spaces and hyphens are ignored. A value that is not a SHA-256 fingerprint raises `EArgumentException`. Only an empty string turns pinning off.
* The fingerprint is checked after the TLS handshake and before the request is sent. If it does not match, the connection is closed and `EHttpCertificatePinException` is raised. The server does not receive the url, headers or body.
* Every connection is checked, including redirects and reused connections. To follow a redirect to another server, pin the certificate of that server too.
* A `http` url, or a redirect to one, always fails when there is a pin, because there is no certificate to check.

### Pinning and AllowSelfSignedCertificates

| CertificateFingerprints | AllowSelfSignedCertificates | Accepted certificates |
| --- | --- | --- |
| empty | false | Certificates that Windows trusts, for the correct host name |
| empty | true | **Any certificate**. An attacker who can intercept the connection can read everything, including credentials |
| set | false or true | Only the pinned certificates |

A pin replaces the normal validation, so a pinned certificate can be self-signed, expired or issued for another host name. You do not need `AllowSelfSignedCertificates` with a pin, and it does not weaken the pin.

### Getting the fingerprint

After a request, `LastServerCertificateFingerprint` has the fingerprint of the certificate that the server presented. It is also set when the certificate was rejected, so you can get the fingerprint for the user to check without accepting the certificate:

```delphi
  try
    client.Get(client.CreateRequest('/'));
  except
    on E : EHttpClientException do
      if (E.ErrorCode = ERROR_WINHTTP_SECURE_FAILURE) and //declared in VSoft.WinHttp.Api
         UserAcceptsFingerprint(client.LastServerCertificateFingerprint) then
        client.CertificateFingerprints := client.LastServerCertificateFingerprint;
  end;
```

If you use `AllowSelfSignedCertificates` for this first request, do not send credentials with it. The user must compare the fingerprint with the one shown by the server itself, otherwise they might accept the certificate of an attacker.

The value is cleared at the start of each request, and stays empty if no certificate was received.
