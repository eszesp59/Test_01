using System;

namespace WcfService
{
    public class Service1 : IService1
    {
    public string UniverzalisFogado(string RelationShipName, string MessageFormat, string MessageData)
    {
        // Itt történik az adatok feldolgozása a MessageFormat alapján.
        // Egyelőre egy egyszerű választ adunk vissza a teszteléshez.
        return $"Received data for {RelationShipName} with format {MessageFormat}. Data: {MessageData}";
    }
    }
}