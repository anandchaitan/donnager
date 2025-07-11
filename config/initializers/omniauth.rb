Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
           ENV['GOOGLE_CLIENT_ID'],
           ENV['GOOGLE_CLIENT_SECRET'],
           {
             scope: 'email,profile',
             prompt: 'select_account',
             access_type: 'online'
           }
  provider :microsoft_graph, ENV['MS_CLIENT_ID'], ENV['MS_CLIENT_SECRET'],
           scope: 'openid email profile User.Read'


end
