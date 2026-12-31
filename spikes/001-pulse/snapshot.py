import json, subprocess, signal
signal.alarm(25)
with subprocess.Popen(['codex','app-server'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as server:
    def rpc(method, params, id=None):
        msg=dict(method=method,params=params)
        if id: msg['id']=id
        print(json.dumps(msg),file=server.stdin,flush=True)
        if id:
            for line in server.stdout:
                reply=json.loads(line)
                if reply.get('id')==id:
                    if 'error' in reply: raise SystemExit('Codex request failed: '+method)
                    return reply['result']
            raise SystemExit('Codex disconnected')
    rpc('initialize',{'clientInfo':{'name':'pulse','version':'0.1'}},1)
    rpc('initialized',{})
    limits=rpc('account/rateLimits/read',None,2)['rateLimits']
    for key in ('primary','secondary'):
        w=limits.get(key)
        if w: print(w['windowDurationMins'],w['usedPercent'],w.get('resetsAt') or 0)
    server.terminate()
