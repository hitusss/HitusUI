function HitusUI:LeaveChatChannels()
  local channels = { GetChannelList() }
  for nameIndex = 2, #channels, 3 do
    LeaveChannelByName(channels[nameIndex])
  end
end
