using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.ServiceModel;
using System.Text;

namespace WcfService
{
    public class Service1 : IService1
    {
        public string UniverzalisFogado(string RelationShipName,
                                         string MessageFormat,
                                         string MessageData)
        {
            // Basic implementation - can be extended
            return string.Format("Received message for {0} in {1} format.", RelationShipName, MessageFormat);
        }
    }
}