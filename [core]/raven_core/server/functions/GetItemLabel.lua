return function(item)
    if ESX.Items[item] then
        return ESX.Items[item].label
    else
        ESX.Trace('error', ("Attemting to get invalid Item -> ^5%s"):format(item), true)
    end
end