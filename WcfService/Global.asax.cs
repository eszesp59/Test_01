using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Routing;
using System.Web.Security;
using System.Web.SessionState;
using SwaggerWcf;
using System.ServiceModel.Activation;


namespace WcfService
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e)
        {
            RouteTable.Routes.Add(new ServiceRoute("api-docs", new SwaggerWcfEndpoint(), typeof(SwaggerWcf.ISwaggerWcfEndpoint)));
        }
    }
}