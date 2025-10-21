using System.ServiceModel;
using System.ServiceModel.Web;

namespace WcfService
{
    [ServiceContract]
    public interface IService1
    {
        [OperationContract]
        [WebInvoke(Method = "PUT",
            UriTemplate = "UniverzalisFogado/{RelationShipName}/{MessageFormat}",
            RequestFormat = WebMessageFormat.Json,
            ResponseFormat = WebMessageFormat.Json,
            BodyStyle = WebMessageBodyStyle.Bare)]
        string UniverzalisFogado(string RelationShipName,
                                 string MessageFormat,       //  ("XML", "BASE64", "TXT", JSON)
                                 string MessageData
                                );
    }
}