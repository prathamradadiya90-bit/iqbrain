import os
import re

root = r'F:\Security project\A1\iqbrain\knowiq_app'
dart_files = []
for base in ['lib', 'test']:
    for dp, _, fns in os.walk(os.path.join(root, base)):
        for fn in fns:
            if fn.endswith('.dart'):
                dart_files.append(os.path.join(dp, fn))

old_symbols = [
    r'CognitiveField\.logicalReasoning',
    r'CognitiveField\.numericalReasoning',
    r'CognitiveField\.patternRecognition',
    r'CognitiveField\.fluidAbstract',
    r'CognitiveField\.shortTermMemory',
    r'CognitiveField\.auditoryProcessing',
    r'QuestionMechanic\.mcqChip',
    r'QuestionMechanic\.matrixGrid',
    r'QuestionMechanic\.sequenceStrip',
    r'QuestionMechanic\.memorySpan',
    r'QuestionMechanic\.spatialRotate',
    r'QuestionMechanic\.audioVisual',
    r'AgeTier\.preschool',
    r'AgeTier\.earlyLearner',
    r'AgeTier\.child',
    r'AgeTier\.youngAdult',
    r'AgeTier\.olderAdult',
]

issues = []
for f in dart_files:
    txt = open(f, encoding='utf-8').read()
    for pat in old_symbols:
        for _ in re.finditer(pat, txt):
            issues.append((os.path.relpath(f, root), pat))
    for m in re.finditer(r"import\s+'([^']+)'", txt):
        imp = m.group(1)
        if imp.startswith('package:') or imp.startswith('dart:'):
            if imp.startswith('package:knowiq_app/'):
                target = os.path.join(root, 'lib', imp[len('package:knowiq_app/'):].replace('/', os.sep))
                if not os.path.exists(target):
                    issues.append((os.path.relpath(f, root), f'Missing package import: {imp}'))
            continue
        target = os.path.normpath(os.path.join(os.path.dirname(f), imp.replace('/', os.sep)))
        if not os.path.exists(target):
            issues.append((os.path.relpath(f, root), f'Missing relative import: {imp}'))

print('Checked', len(dart_files), 'Dart files.')
print('Issues found:', len(issues))
for i in issues:
    print('  ISSUE:', i)
