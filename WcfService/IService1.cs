using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.ServiceModel;
using System.ServiceModel.Web;
using System.Text;

namespace WcfService
{
    [ServiceContract]
    public interface IService1
    {
        [OperationContract]
        [WebInvoke(Method = "PUT",
            UriTemplate = "UniverzalisFogado?RelationShipName={RelationShipName}&MessageFormat={MessageFormat}",
            RequestFormat = WebMessageFormat.Json,
            ResponseFormat = WebMessageFormat.Json,
            BodyStyle = WebMessageBodyStyle.WrappedRequest)]
        string UniverzalisFogado(string RelationShipName,
                                 string MessageFormat,       //  ("XML", "BASE64", "TXT", JSON)
                                 string MessageData
                                );
    }
}