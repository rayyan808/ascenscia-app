class BioviaAPI {
  static final String defaultURL = "https://sandbox.sciencecloud.com/";
  static final String login = "project/api/v1/security/tokens";
  static final String me = "experiments/api/v1/me";
  static String experiments =
      "experiments/api/v1/experiments?\$top=20\&\$skip=%s\&\$format=json";
  static String search =
      "experiments/api/v1/experiments?\$filter=%s\&\$format=json";
  static String protocols =
      "experiments/api/v1/experiments/%s/sections?\$format=json\&\$expand=sectiondata";
  static String sections =
      "experiments/api/v1/experiments/%s/sections?\$format=json\&\$expand=sectiondata";
    static String protocolOverwrite =
      "experiments/api/v1/sections/%s?overwriteSectionData=true";
  static final Map<String, dynamic> noteObject = {
    "sectiontypeid": "32",
    "title": "Ascenscia Notes",
    "sectiondata": [
      {
        "datatypeid": "30",
        "Formats": [
          {"Mimetype": "text/html", "Content": "%s"}
        ]
      }
    ]
  };
  static final xml =
      '''<Section xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
        <sectiontypeid>11</sectiontypeid>
        <title>Ascenscia image: %s </title>
        <sectiondata>
          <Data>
            <datatypeid>1</datatypeid>
            <Properties xsi:type="ImageParagraphMetaData">
                <!--Put filename for image 1 here. Properties tag is optional, If omitted, default filename will be generated -->
              <FileName>image.jpg</FileName>
            </Properties>
            <Formats>
              <Format>
                <!--image/jpeg or image/png can be used, make sure it matches the Content!-->
                <Mimetype>image/jpeg</Mimetype>
                <!--Insert Base64-encoded image file data for the first page image this Content tag -->
                <Content xsi:type="xsd:base64Binary">%s
                </Content>
              </Format>
            </Formats>
          </Data>
        </sectiondata>
      </Section>
                ''';
}
