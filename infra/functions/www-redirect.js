function handler(event){
  var request = event.request;
  var host = request.headers.host.value;

  if (host === 'www.bernybravo.com') {
    return {
      statusCode: 301,
      statusDescription: 'Moved Permanently',
      headers: {
        location: {value: 'https://bernybravo.com' + request.uri}
      }
    };
  }
  return request;
}
