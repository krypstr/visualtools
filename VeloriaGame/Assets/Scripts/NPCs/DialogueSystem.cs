using UnityEngine;
using System.Collections.Generic;

namespace Veloria.NPCs
{
    [System.Serializable]
    public class DialogueNode
    {
        public string   nodeId;
        [TextArea(2,4)]
        public string   text;
        public string[] choiceLabels;
        public string[] choiceNextIds;   // nodeId to jump to per choice
        public string   questStartId;    // Optionally start a quest on this node
        public bool     isEndNode;
    }

    public class DialogueSystem : MonoBehaviour
    {
        public static DialogueSystem Instance { get; private set; }

        [Header("Dialogue Nodes")]
        public List<DialogueNode> nodes;

        private DialogueNode  _current;
        private System.Action _onEnd;

        // UI callback
        public System.Action<DialogueNode> onNodeShow;
        public System.Action               onDialogueEnd;

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
        }

        public void StartDialogue(string startNodeId, System.Action onEndCallback = null)
        {
            _onEnd   = onEndCallback;
            _current = GetNode(startNodeId);
            if (_current == null) return;
            ShowNode(_current);
        }

        public void SelectChoice(int choiceIndex)
        {
            if (_current == null) return;
            if (choiceIndex >= _current.choiceNextIds.Length) return;

            string nextId = _current.choiceNextIds[choiceIndex];
            if (string.IsNullOrEmpty(nextId) || _current.isEndNode)
            {
                EndDialogue();
                return;
            }

            _current = GetNode(nextId);
            if (_current != null) ShowNode(_current);
            else EndDialogue();
        }

        void ShowNode(DialogueNode node)
        {
            if (!string.IsNullOrEmpty(node.questStartId))
                Quests.QuestManager.Instance?.StartQuest(node.questStartId);

            onNodeShow?.Invoke(node);

            if (node.isEndNode)
                Invoke(nameof(EndDialogue), 0.5f);
        }

        void EndDialogue()
        {
            _current = null;
            _onEnd?.Invoke();
            onDialogueEnd?.Invoke();
        }

        DialogueNode GetNode(string id)
            => nodes.Find(n => n.nodeId == id);
    }
}
